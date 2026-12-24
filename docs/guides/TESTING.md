# Testing

```bash
npm test
```

Vitest, in [`tests/`](../../tests): password rules, time formatting, theme choice, villa text helpers
and translation parity across the four languages.

Not covered: React pages, database rules and Edge Functions. These were checked by hand.
CI (`.github/workflows/ci.yml`) runs lint, tests, type check and build.
