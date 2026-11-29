-- To'lanmagan "pending" bronlar 12 soatdan keyin avtomatik bekor bo'ladi (sanalar bo'shaydi).
create extension if not exists pg_cron;

create or replace function public.expire_unpaid_bookings()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare n integer;
begin
  update public.bookings
     set status = 'cancelled', cancelled_at = now()
   where status = 'pending'
     and paid_at is null
     and created_at < now() - interval '12 hours';
  get diagnostics n = row_count;
  return n;
end;
$$;

revoke all on function public.expire_unpaid_bookings() from public, anon, authenticated;

-- Yangi bron oldidan ham eskirganlarni tozalaymiz (cron kutmasdan sana bo'shaydi)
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

  perform public.expire_unpaid_bookings();

  new.villa_name        := v.name;
  new.total_price       := (new.check_out - new.check_in) * v.price;
  new.status            := 'pending';
  new.cancelled_at      := null;
  new.paid_at           := null;
  new.stripe_session_id := null;
  return new;
end;
$function$;

select cron.schedule('expire-unpaid-bookings', '*/5 * * * *', $$select public.expire_unpaid_bookings()$$);