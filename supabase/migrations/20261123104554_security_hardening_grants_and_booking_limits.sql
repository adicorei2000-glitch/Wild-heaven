-- 1) Jadval huquqlarini minimumga tushiramiz (RLS bilan birga ikkinchi qatlam)
revoke all on all tables in schema public from anon, authenticated;
grant select on public.villas to anon;
grant select, insert, update, delete on public.villas to authenticated;
grant select, insert on public.bookings to authenticated;
grant select, insert, delete on public.reviews to authenticated;
grant select, insert, delete on public.favorites to authenticated;
grant select, insert on public.booking_messages to authenticated;
grant select on public.admins to authenticated;
grant select on public.blocked_dates to authenticated;

-- 2) Bron kiritishda qo'shimcha cheklovlar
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

  if new.guests > v.max_guests then
    raise exception 'Bu villa ko''pi bilan % mehmon uchun', v.max_guests
      using errcode = '22023';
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

  -- Sanalarni "ushlab turish"ga qarshi: to'lanmagan kutilayotgan bronlar soni cheklangan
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
  return new;
end;
$function$;