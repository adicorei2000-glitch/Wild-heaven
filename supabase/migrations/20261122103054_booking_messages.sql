-- Mehmon va ega o'rtasida bron bo'yicha xabarlar. Mehmon faqat o'z broni, admin hammasi.
create table if not exists public.booking_messages (
  id bigint generated always as identity primary key,
  booking_id bigint not null references public.bookings (id) on delete cascade,
  sender_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  from_admin boolean not null default false,
  body text not null check (char_length(btrim(body)) between 1 and 1000),
  created_at timestamptz not null default now()
);
create index if not exists booking_messages_booking_idx on public.booking_messages (booking_id, created_at);
alter table public.booking_messages enable row level security;

drop policy if exists booking_messages_select on public.booking_messages;
create policy booking_messages_select on public.booking_messages
  for select to authenticated
  using (
    public.is_admin()
    or exists (select 1 from public.bookings b where b.id = booking_id and b.user_id = (select auth.uid()))
  );

drop policy if exists booking_messages_insert on public.booking_messages;
create policy booking_messages_insert on public.booking_messages
  for insert to authenticated
  with check (
    sender_id = (select auth.uid())
    and (
      public.is_admin()
      or exists (select 1 from public.bookings b where b.id = booking_id and b.user_id = (select auth.uid()))
    )
  );
-- yangilash/o'chirish siyosati yo'q: xabar yuborilgach o'zgarmaydi

-- Soxtalashtirishdan va spamdan himoya: kim yuborganini bazaning o'zi belgilaydi, soatiga 20 tadan ko'p emas
create or replace function public.booking_messages_before_insert()
returns trigger
language plpgsql security definer
set search_path = public
as $$
begin
  new.sender_id := auth.uid();
  new.from_admin := public.is_admin();
  new.body := btrim(new.body);
  if (select count(*) from public.booking_messages
       where sender_id = new.sender_id and created_at > now() - interval '1 hour') >= 20 then
    raise exception 'Juda ko''p xabar. Birozdan keyin urinib ko''ring' using errcode = '54000';
  end if;
  return new;
end;
$$;
revoke execute on function public.booking_messages_before_insert() from public, anon, authenticated;

drop trigger if exists booking_messages_bi on public.booking_messages;
create trigger booking_messages_bi before insert on public.booking_messages
  for each row execute function public.booking_messages_before_insert();