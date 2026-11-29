-- Admin villani ma'lum kunlarga bron uchun yopadi (ta'mir, egasi foydalanadi). end_date — bronlardagi check_out kabi, shu kunning o'zi band emas.
create extension if not exists btree_gist;

create table if not exists public.blocked_dates (
  id bigint generated always as identity primary key,
  villa_id integer not null references public.villas (id) on delete cascade,
  start_date date not null,
  end_date date not null,
  reason text not null default '' check (char_length(reason) <= 200),
  created_at timestamptz not null default now(),
  check (end_date > start_date),
  constraint blocked_dates_no_overlap exclude using gist (villa_id with =, daterange(start_date, end_date, '[)') with &&)
);
alter table public.blocked_dates enable row level security;

drop policy if exists blocked_dates_admin_select on public.blocked_dates;
create policy blocked_dates_admin_select on public.blocked_dates
  for select to authenticated using (public.is_admin());
-- yozish faqat quyidagi RPC'lar orqali (insert/update/delete siyosati yo'q)

create or replace function public.admin_block_dates(p_villa_id integer, p_start date, p_end date, p_reason text default '')
returns bigint
language plpgsql security definer
set search_path = public
as $$
declare new_id bigint;
begin
  if not public.is_admin() then
    raise exception 'Ruxsat yo''q' using errcode = '42501';
  end if;
  if p_end <= p_start then
    raise exception 'Noto''g''ri sanalar' using errcode = '22023';
  end if;
  if exists (
    select 1 from public.bookings b
     where b.villa_id = p_villa_id and b.status <> 'cancelled'
       and daterange(b.check_in, b.check_out, '[)') && daterange(p_start, p_end, '[)')
  ) then
    raise exception 'Bu sanalarda bron bor' using errcode = '23P01';
  end if;
  insert into public.blocked_dates (villa_id, start_date, end_date, reason)
  values (p_villa_id, p_start, p_end, left(coalesce(p_reason, ''), 200))
  returning id into new_id;
  return new_id;
end;
$$;

create or replace function public.admin_unblock_dates(p_id bigint)
returns void
language plpgsql security definer
set search_path = public
as $$
begin
  if not public.is_admin() then
    raise exception 'Ruxsat yo''q' using errcode = '42501';
  end if;
  delete from public.blocked_dates where id = p_id;
end;
$$;

revoke execute on function public.admin_block_dates(integer, date, date, text) from public, anon;
revoke execute on function public.admin_unblock_dates(bigint) from public, anon;
grant execute on function public.admin_block_dates(integer, date, date, text) to authenticated;
grant execute on function public.admin_unblock_dates(bigint) to authenticated;

-- Hamma ko'radigan band sanalar endi yopilgan kunlarni ham o'z ichiga oladi (sabab ko'rinmaydi)
create or replace function public.get_booked_ranges(p_villa_id integer)
returns table (check_in date, check_out date)
language sql stable security definer
set search_path = public
as $$
  select r.check_in, r.check_out from (
    select b.check_in, b.check_out
      from public.bookings b
     where b.villa_id = p_villa_id and b.status <> 'cancelled' and b.check_out >= current_date
    union all
    select d.start_date, d.end_date
      from public.blocked_dates d
     where d.villa_id = p_villa_id and d.end_date >= current_date
  ) r
  order by r.check_in;
$$;

create or replace function public.get_available_villa_ids(p_check_in date, p_check_out date)
returns setof integer
language sql stable security definer
set search_path = public
as $$
  select v.id
    from public.villas v
   where p_check_out > p_check_in
     and not exists (
       select 1 from public.bookings b
        where b.villa_id = v.id and b.status <> 'cancelled'
          and daterange(b.check_in, b.check_out, '[)') && daterange(p_check_in, p_check_out, '[)')
     )
     and not exists (
       select 1 from public.blocked_dates d
        where d.villa_id = v.id
          and daterange(d.start_date, d.end_date, '[)') && daterange(p_check_in, p_check_out, '[)')
     )
$$;

-- Yopilgan sanalarga bron qilib bo'lmaydi (xuddi band sana kabi xato kodi: 23P01)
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

  if exists (
    select 1 from public.blocked_dates d
     where d.villa_id = new.villa_id
       and daterange(d.start_date, d.end_date, '[)') && daterange(new.check_in, new.check_out, '[)')
  ) then
    raise exception 'Bu sanalar band' using errcode = '23P01';
  end if;

  perform public.expire_unpaid_bookings();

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