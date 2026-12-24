# Security audit (24 December 2026)

A code review and `npm audit`, not a penetration test.

## In place
- Row Level Security and reduced table grants for `anon` and `authenticated`.
- Price, status and payment fields are set by a database trigger; unpaid bookings are limited.
- Edge Functions check the user (and `is_admin()` for admin actions); CORS uses an allow-list;
  the Stripe webhook verifies the signature.
- Password rules (8-72 characters, letter and digit); email confirmation enabled in Supabase.
- Content-Security-Policy and security headers.
- A pattern search of tracked files found no Stripe or Resend secret keys.

## Open findings
| Finding | Severity (npm) | Note |
| --- | --- | --- |
| `react-router` / `react-router-dom` advisories | high (production) | `npm audit fix` is available, not applied yet. The app is a client-side SPA; each advisory was not assessed. |
| All dependencies incl. development | 1 critical, 1 high, 6 moderate | Review and update. |
| No automated tests for RLS policies or Edge Functions | - | Add them. |
