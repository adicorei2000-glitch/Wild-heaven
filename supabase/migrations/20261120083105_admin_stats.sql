create or replace function public.admin_stats()
returns jsonb
language plpgsql stable security definer
set search_path = public
as $$
declare r jsonb;
begin
  if not public.is_admin() then
    raise exception 'Ruxsat yo''q' using errcode = '42501';
  end if;
  select jsonb_build_object(
    'total', count(*),
    'pending', count(*) filter (where status = 'pending'),
    'confirmed', count(*) filter (where status = 'confirmed'),
    'cancelled', count(*) filter (where status = 'cancelled'),
    'revenue', coalesce(sum(total_price) filter (where paid_at is not null and refunded_at is null), 0),
    'revenue_30d', coalesce(sum(total_price) filter (where paid_at is not null and refunded_at is null and paid_at >= now() - interval '30 days'), 0),
    'refunded', coalesce(sum(total_price) filter (where refunded_at is not null), 0),
    'nights', coalesce(sum(check_out - check_in) filter (where status = 'confirmed'), 0),
    'top_villas', coalesce((
      select jsonb_agg(t order by t.bookings desc, t.revenue desc)
      from (
        select villa_name as name,
               count(*) filter (where status <> 'cancelled') as bookings,
               coalesce(sum(total_price) filter (where paid_at is not null and refunded_at is null), 0) as revenue
          from public.bookings
         group by villa_name
         having count(*) filter (where status <> 'cancelled') > 0
         order by 2 desc, 3 desc
         limit 5
      ) t
    ), '[]'::jsonb)
  ) into r
  from public.bookings;
  return r;
end;
$$;
revoke execute on function public.admin_stats() from public, anon;
grant execute on function public.admin_stats() to authenticated;