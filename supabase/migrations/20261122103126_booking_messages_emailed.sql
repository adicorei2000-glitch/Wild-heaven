-- Xabar uchun email faqat bir marta yuborilsin (notify-booking service role orqali belgilaydi)
alter table public.booking_messages add column if not exists emailed_at timestamptz;