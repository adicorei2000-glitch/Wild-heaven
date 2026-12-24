# Style guide

- TypeScript; keep `tsc` free of errors, no unused variables or parameters.
- Function components; hooks follow the rules of hooks.
- File names: match the folder you are editing; import with the `@/` alias where used.
- All UI text goes through i18next, in all four locale files (a test checks parity).
- Styling with Tailwind classes; reuse shadcn components.
- Secrets never in the repository.

Linter: Oxlint, configured in [`.oxlintrc.json`](../../.oxlintrc.json). Run `npm run lint`.
