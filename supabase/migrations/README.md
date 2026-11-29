# Database migrations

Exact copies of the migrations applied to the live Supabase project, in order.
Each file is byte-identical to the SQL stored in `supabase_migrations.schema_migrations`.

## Rebuilding on a new project

1. Run [`../setup.sql`](../setup.sql) once. It is the baseline: `villas`, `bookings`,
   `favorites`, the `bookings_before_insert` trigger and `get_booked_ranges()`.
2. Run every file in this folder in filename order (or `supabase db push`).
3. Deploy the Edge Functions from [`../functions`](../functions) and set their secrets.

> Not tested on a blank database yet. Every table, column, function, trigger, policy,
> bucket and cron job found in the live project does appear in `setup.sql` plus these files.

## Things to know

- `20261110111713_revoke_rls_auto_enable_execute` needs `public.rls_auto_enable()`,
  which only exists on projects where Supabase created it. If it is missing, skip the file.
- `20261120103417_review_images` hardcodes the Storage URL
  `https://cezfzevpmsrdllbmfgzl.supabase.co/storage/v1/object/public/review-images/%`.
  Change it to your own project URL.
- `20261120080932_expire_unpaid_bookings` needs the `pg_cron` extension enabled.
- Edge Functions and their secrets are not part of the SQL.
- The old numbered files `supabase/02_…` to `20_…` are historical notes and are partly
  incomplete. Use this folder instead.
