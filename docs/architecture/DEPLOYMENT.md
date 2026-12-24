# Deployment

Live: <https://wild-heaven-5f7f.vercel.app/> and <https://adicorei2000-glitch.github.io/Wild-heaven/>

- **GitHub Pages:** every push to `main` runs `.github/workflows/deploy.yml`.
  Repository secrets: `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY`.
- **Vercel:** builds the same repository; `vercel.json` sets SPA rewrites and security headers.
- **Backend:** Supabase (SQL in `supabase/migrations/`, functions in `supabase/functions/`).

GitHub Pages cannot set HTTP headers, so the build injects a Content-Security-Policy meta tag.
Setup details are in [RUN.md](../guides/RUN.md).
