# Task 1 — Happy Path Login

**Difficulty:** easier
**Estimated time:** ~8 minutes
**Expected winner:** **CLI** paradigm (~2–3× cheaper than MCP on this task — measure to confirm)

---

## Goal

Verify that signing in with `admin` / `password123` redirects to `/dashboard` and that the dashboard shows the text `Welcome, admin`.

## Before you start

1. The Spring Boot app must be running locally:
   ```
   ./mvnw spring-boot:run          # Linux / macOS
   .\mvnw.cmd spring-boot:run      # Windows
   ```
2. Open `http://localhost:8080` in a browser once to confirm the login page loads. Leave the app running in a separate terminal for the whole lab.
3. Open `opencode` in a fresh terminal inside the repo root.
4. In a **third terminal**, launch the live token dashboard so you can watch tokens / cost / latency update per round:
   ```
   python scripts/token-dashboard.py --baseline
   ```
   `--baseline` zeroes out the counters at launch so each round shows a clean delta. Restart the dashboard (`Ctrl+C`, re-run) between paradigms to reset the baseline.

## Step A — CLI paradigm

1. Confirm `opencode.json` has `"mcp.playwright.enabled": false`. (It is by default.)
2. In the OpenCode TUI, run:
   ```
   /test-cli Verify signing in with admin / password123 redirects to /dashboard and that the page contains the text "Welcome, admin".
   ```
3. Watch the agent:
   - It should write a new file under `playwright/tests/`.
   - It should run `cd playwright && npx playwright test`.
   - It should report PASS.
4. Record your metrics in the table below.

## Step B — MCP paradigm

1. Exit OpenCode (`Ctrl+C` or `/exit`).
2. Edit `opencode.json` — flip `"mcp.playwright.enabled"` from `false` to `true`.
3. Start `opencode` again (MCP tool catalog only loads on startup).
4. In the TUI, run:
   ```
   /test-mcp Verify signing in with admin / password123 redirects to /dashboard and that the page contains the text "Welcome, admin".
   ```
5. Watch the agent call `browser_navigate`, `browser_type`, `browser_click`, `browser_snapshot` — no test file should be created.
6. Record your metrics in the table below.

## Step C — Compare

Fill this table from your own session. Read numbers from `scripts/token-dashboard.py` (live dashboard) or the OpenCode TUI status bar at the bottom of the TUI:

| Metric             | CLI paradigm | MCP paradigm |
|--------------------|--------------|--------------|
| Input tokens       |              |              |
| Output tokens      |              |              |
| Total tokens       |              |              |
| Wall-clock latency |              |              |
| Estimated cost     |              |              |
| Outcome            |              |              |

## Reflection

- Which paradigm used fewer tokens on this task? Did the result match the "CLI wins" expectation?
- Where did MCP's overhead come from? (Hint: inspect the tool catalog size that loads when MCP is enabled.)
- Would you pick CLI for all similar linear verification tasks? Why or why not?

## Stuck?

- Agent loops or hangs for > 60 seconds → `Ctrl+C`, start fresh session, try again.
- "Port 8080 already in use" → the app is already running; verify with `http://localhost:8080`.
- MCP tools unavailable → check `opencode.json` `enabled` flag, then **restart** OpenCode.
- Raise your hand — a mentor is circulating.
