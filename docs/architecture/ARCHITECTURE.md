# Architecture

```mermaid
flowchart LR
  B[Browser: React SPA] -->|HTTPS, anon key + user JWT| S[(Supabase: Postgres, Auth, Storage)]
  B --> F[Edge Functions]
  F --> S
  F --> P[Stripe test mode]
  F --> M[Resend email]
  G[GitHub Pages / Vercel] -->|static files| B
```

Business rules (no double booking, price, permissions) are enforced in the database with
Row Level Security, a trigger and an exclusion constraint, so the browser is not trusted.

## Critique of the current design
- `src/pages/admin.tsx` (about 580 lines) and `villadetails.tsx` (about 550) do too much; split by tab and section.
- Feature components live in `components/ui/` next to generic shadcn components.
- Automated tests cover only pure helpers and translations, not database rules or Edge Functions.
- The list of allowed origins is repeated in several Edge Functions.
- Old numbered SQL files duplicate `supabase/migrations/`.
- Rebuilding the database on a blank project has not been tested.
