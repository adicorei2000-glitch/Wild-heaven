-- Mehmon o'z bronining sanasini o'zgartiradi.
-- To'lanmagan bron: sanalar va narx qayta hisoblanadi (eski Stripe sessiyasi bekor qilinadi).
-- To'langan bron: faqat kechalar soni bir xil bo'lsa (narx o'zgarmaydi) va kirishga kamida 48 soat qolgan bo'lsa.
create or replace function public.change_booking_dates(p_booking_id bigint, p_check_in date, p_check_out date)
returns void
language plpgsql security definer
set search_path = public
as $$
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
    update public.bookings
       set check_in = p_check_in,
           check_out = p_check_out,
           total_price = (p_check_out - p_check_in) * v.price,
           stripe_session_id = null
     where id = b.id;
  end if;
end;
$$;
revoke execute on function public.change_booking_dates(bigint, date, date) from public, anon;
grant execute on function public.change_booking_dates(bigint, date, date) to authenticated;