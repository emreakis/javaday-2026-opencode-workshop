# JavaDay İstanbul 2026 — OpenCode Workshop

**Stop Burning Tokens: Mastering Context & Cost in AI Coding Agents with OpenCode**

A hands-on workshop comparing two paradigms for AI coding agents — Playwright **CLI** tools vs **MCP** servers — against the same Spring Boot login task, measuring tokens, latency, and cost live.

- **When:** April 18, 2026 · 15:40–17:00
- **Where:** JavaDay İstanbul, Elite World Grand Küçükyalı Hotel
- **Speaker:** Emre Akış · [backendguru.com](https://backendguru.com) · [LinkedIn](https://www.linkedin.com/in/emreakis/)

---

## What's in this repo

```
.
├── src/                  # Spring Boot 3.3 + Java 21 login demo (two intentional bugs)
├── playwright/           # Playwright CLI harness — agent writes tests here
├── labs/                 # Two hands-on tasks for the 17-min lab slot
├── docs/                 # Decision matrix + troubleshooting
├── .opencode/commands/   # /test-cli /test-mcp /measure /reset
├── AGENTS.md             # Pre-configured project context for OpenCode
├── opencode.json         # Provider (openai/gpt-5.4) + MCP config
└── scripts/              # verify.sh / verify.ps1 readiness + token-dashboard.py
```

## Quickstart

```bash
git clone https://github.com/backendguru/javaday-2026-opencode-workshop.git
cd javaday-2026-opencode-workshop

./mvnw spring-boot:run          # Linux / macOS
.\mvnw.cmd spring-boot:run      # Windows PowerShell
```

Open `http://localhost:8080` — log in with `admin` / `password123`.

## Before the workshop

Complete [`SETUP.md`](./SETUP.md) **before you arrive** — the 17-minute hands-on lab is for learning, not installing. Verify with:

```bash
./scripts/verify.sh             # Linux / macOS
.\scripts\verify.ps1            # Windows PowerShell
```

## During the workshop

- Round 1 (happy path) and Round 2 (error + visual) are driven live from the stage.
- Lab files: [`labs/task-1-happy-path.md`](./labs/task-1-happy-path.md) and [`labs/task-2-error-handling.md`](./labs/task-2-error-handling.md) — pick one, complete fully.
- The decision framework lives at [`docs/decision-matrix.md`](./docs/decision-matrix.md) — this is the take-home artifact.

## Intentional bugs

Two bugs are baked into `src/main/resources/templates/login.html`. They are the point of the workshop — **do not fix them**.

1. Login error message renders **after** the form (should be before, for accessibility).
2. Submit button has no disabled state and no spinner during authentication.

Details in [`AGENTS.md`](./AGENTS.md).

## Post-workshop

- Feedback / questions: [GitHub Issues](https://github.com/backendguru/javaday-2026-opencode-workshop/issues) or `emre@backendguru.com`
- Deeper dive: 6-week course at [backendguru.com](https://backendguru.com)

## License

MIT — see [LICENSE](./LICENSE).
