# Workshop Demo Project

JavaDay İstanbul 2026 workshop — "Stop Burning Tokens: Mastering Context & Cost in AI Coding Agents with OpenCode".

## Stack

- Spring Boot 3.3.5, Java 21, Thymeleaf, Spring Security (form login, in-memory user store)
- Maven (wrapper included at `./mvnw` / `mvnw.cmd`)
- Playwright for browser testing — two paradigms live in this repo:
  - **CLI:** tests written under `playwright/tests/`, executed with `cd playwright && npx playwright test`
  - **MCP:** Playwright MCP server (`@playwright/mcp@latest`), direct browser interaction, no test files

## How to run the app

```
./mvnw spring-boot:run        # Linux / macOS
.\mvnw.cmd spring-boot:run    # Windows PowerShell
```

Open `http://localhost:8080`. Default credentials: `admin` / `password123`.

## Test conventions

- CLI-paradigm browser tests go in `playwright/tests/<feature>.spec.ts`.
- MCP-paradigm runs never create test files — they interact with the live browser directly.
- Always capture token usage, latency, and cost before and after each run (measurement is part of the workshop). The bundled `scripts/token-dashboard.py` is the live dashboard — run it in a dedicated terminal (`python scripts/token-dashboard.py --baseline` for per-round deltas).

## Known issues — DO NOT FIX WITHOUT PERMISSION

These are intentional bugs used as workshop exercises. Detect, don't fix.

1. **Login error message position** — the `<div class="message error">` on `src/main/resources/templates/login.html` renders *after* the `<form>` close tag. Accessibility requires it *above* the form so screen readers announce it before the fields.
2. **No submit button loading state** — the `<button type="submit">` on the login form has no `disabled` attribute and no spinner while authentication is in progress.

## Paradigm selection

Commands available (`/test-cli`, `/test-mcp`, `/measure`, `/reset`) map to the two paradigms. Default MCP server state is `enabled: false` in `opencode.json` — toggle to `true` when switching to MCP rounds.

## Observability

- Live token / cost / latency dashboard: `python scripts/token-dashboard.py` (reads OpenCode's SQLite store directly, refreshes every 2 s, filters to the current project).
- Snapshot alternative: `opencode stats --project "" --days 1`.
- Third-party `ocsight` / `oh-my-opencode-dashboard` are not compatible with OpenCode 1.4.x SQLite layout — do not recommend them to participants.

## Style

- Commit messages: English, small diffs.
- Java: match existing controller/config style (no `@Autowired` on fields — constructor injection or method-param injection only).
- Templates: Thymeleaf 3, inline `<style>` blocks are acceptable for this demo (no external CSS pipeline).
