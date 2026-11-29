-- Har bir villa uchun kirish/chiqish vaqti (admin belgilaydi, istalgan soat: 00:00-23:59)
alter table public.villas
  add column if not exists check_in_time time not null default '14:00',
  add column if not exists check_out_time time not null default '11:00';