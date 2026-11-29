alter table public.villas add column if not exists min_nights integer not null default 1;
alter table public.villas drop constraint if exists villas_min_nights_range;
alter table public.villas add constraint villas_min_nights_range check (min_nights between 1 and 30);

create or replace function public.bookings_before_insert()
 returns trigger
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare
  v public.villas%rowtype;
begin
  if new.check_in is null or new.check_out is null or new.guests is null then
    raise exception 'Sana va mehmonlar soni majburiy' using errcode = '23502';
  end if;
  if new.guests < 1 then
    raise exception 'Mehmonlar soni kamida 1 bo''lishi kerak' using errcode = '22023';
  end if;
  if new.check_out <= new.check_in then
    raise exception 'Chiqish sanasi kirishdan keyin bo''lishi kerak' using errcode = '22007';
  end if;
  if new.check_out - new.check_in > 60 then
    raise exception 'Bir bron ko''pi bilan 60 kecha bo''lishi mumkin' using errcode = '22023';
  end if;
  if new.check_in > current_date + 730 then
    raise exception 'Sana juda uzoq kelajakda' using errcode = '22007';
  end if;
  select * into v from public.villas where id = new.villa_id;
  if not found then
    raise exception 'Villa topilmadi' using errcode = 'P0002';
  end if;
  if new.check_out - new.check_in < v.min_nights then
    raise exception 'Bu villa uchun kamida % kecha bron qilish kerak', v.min_nights using errcode = 'WH001';
  end if;
  if new.guests > v.max_guests then
    raise exception 'Bu villa ko''pi bilan % mehmon uchun', v.max_guests using errcode = '22023';
  end if;
  if new.check_in < current_date - 1 then
    raise exception 'O''tgan sanaga bron qilib bo''lmaydi' using errcode = '22007';
  end if;
  if exists (
    select 1 from public.blocked_dates d
     where d.villa_id = new.villa_id
       and daterange(d.start_date, d.end_date, '[)') && daterange(new.check_in, new.check_out, '[)')
  ) then
    raise exception 'Bu sanalar band' using errcode = '23P01';
  end if;
  perform public.expire_unpaid_bookings();
  if (select count(*) from public.bookings b
       where b.user_id = new.user_id and b.status = 'pending' and b.paid_at is null) >= 5 then
    raise exception 'To''lanmagan bronlar juda ko''p. Avval ularni to''lang yoki bekor qiling.' using errcode = '54000';
  end if;
  new.villa_name        := v.name;
  new.total_price       := (new.check_out - new.check_in) * v.price;
  new.status            := 'pending';
  new.cancelled_at      := null;
  new.paid_at           := null;
  new.stripe_session_id := null;
  new.refunded_at       := null;
  new.stripe_refund_id  := null;
  new.created_emailed_at := null;
  return new;
end;
$function$;

create or replace function public.change_booking_dates(p_booking_id bigint, p_check_in date, p_check_out date)
 returns void
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
declare
  b public.bookings%rowtype;
  v public.villas%rowtype;
begin
  select * into b from public.bookings where id = p_booking_id and user_id = auth.uid() for update;
  if not found then
    raise exception 'Bron topilmadi' using errcode = 'P0002';
  end if;
  if b.status = 'cancelled' or b.check_out <= current_date then
    raise exception 'Bu bronning sanasini o''zgartirib bo''lmaydi' using errcode = '22023';
  end if;
  if p_check_in is null or p_check_out is null or p_check_out <= p_check_in then
    raise exception 'Noto''g''ri sanalar' using errcode = '22023';
  end if;
  if p_check_in < current_date then
    raise exception 'O''tgan sanaga o''tkazib bo''lmaydi' using errcode = '22007';
  end if;
  if exists (
    select 1 from public.blocked_dates d
     where d.villa_id = b.villa_id
       and daterange(d.start_date, d.end_date, '[)') && daterange(p_check_in, p_check_out, '[)')
  ) then
    raise exception 'Bu sanalar band' using errcode = '23P01';
  end if;

  if b.paid_at is not null then
    if (p_check_out - p_check_in) <> (b.check_out - b.check_in) then
      raise exception 'To''langan bronda kechalar soni o''zgarmasligi kerak' using errcode = '22023';
    end if;
    if b.check_in < current_date + 2 then
      raise exception 'Kirishga 48 soatdan kam qolgan' using errcode = '22023';
    end if;
    update public.bookings set check_in = p_check_in, check_out = p_check_out where id = b.id;
  else
    select * into v from public.villas where id = b.villa_id;
    if p_check_out - p_check_in < v.min_nights then
      raise exception 'Bu villa uchun kamida % kecha bron qilish kerak', v.min_nights using errcode = 'WH001';
    end if;
    update public.bookings
       set check_in = p_check_in,
           check_out = p_check_out,
           total_price = (p_check_out - p_check_in) * v.price,
           stripe_session_id = null
     where id = b.id;
  end if;
end;
$function$;