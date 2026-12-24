# AI Usage Log — Wild Haven

| Week / Milestone | Tool Used | How AI Was Used | Verification / Edits |
| :--- | :--- | :--- | :--- |
| Weeks 2–3 (Vision & Setup) | Claude / Gemini | Helped structure project pitch, MVP scope, and initial VISION.md | Reviewed and updated with solo team details |
| Weeks 4–5 (Process & Product) | Claude / Gemini | Drafted templates for SPRINT_01.md, PERSONAS.md, and USER_STORIES.md | Linked real GitHub Project board (projects/3) and Wild Haven tasks |
| Weeks 6–8 (Architecture) | Claude / Gemini | Outlined architecture notes, deployment steps, and microservices decision | Adjusted to match the actual Wild Haven codebase |
| Weeks 9–11 (Security, Style, Tests) | Claude / Gemini | Helped organize SECURITY.md, STYLE_GUIDE.md, and test documentation | Moved tests to tests/ and verified structure |
| Week 12 (Docs, CI, Checklist) | Claude | Assisted in preparing missing checklist files (docs/README.md, ADRs, CI workflow, PR template) | Reviewed all generated files before adding to the repo |

## Notes (24 December 2026)

- The documents under `docs/` were drafted by Claude from the code and Git history, after the
  20 December deadline.
- 75 of the 86 commits before 23 December carry a `Co-Authored-By: Claude` line.
- Problems in AI-assisted work that needed fixing: the admin calendar failed to load
  ([#3](https://github.com/adicorei2000-glitch/Wild-heaven/issues/3)), and the lock file made on
  macOS broke `npm ci` in Linux CI (CI now uses `npm install`).
