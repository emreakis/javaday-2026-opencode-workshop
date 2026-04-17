# Task 2 — Error Handling + Visual Check

**Difficulty:** harder
**Estimated time:** ~12 minutes
**Expected winner:** **MCP** paradigm (~1.5–2× cheaper and notably faster — measure to confirm)

---

## Goal

Verify that when the login is submitted with **incorrect** credentials, the error message is rendered **above the login form** (accessibility requirement: screen readers should announce the error before the form fields).

> Note: the current implementation has the error message rendered *after* the form. Your job is to **detect** this — do not modify the Spring Boot app.

## Before you start

1. The Spring Boot app must be running (`./mvnw spring-boot:run`).
2. Manually browse to `http://localhost:8080/login?error` once to see the current (incorrect) layout.
3. Open `opencode` in a fresh terminal inside the repo root.
4. In a **third terminal**, launch the live token dashboard so you can watch token accumulation (especially important for this task — CLI often spends ~3× more tokens than MCP due to iterative debugging):
   ```
   python scripts/token-dashboard.py --baseline
   ```
   Restart with `Ctrl+C` + re-run to reset the baseline between paradigms.

## Step A — CLI paradigm

1. Confirm `opencode.json` has `"mcp.playwright.enabled": false`.
2. In the OpenCode TUI, run:
   ```
   /test-cli Verify that when login fails (wrong credentials), the error message element is positioned ABOVE the <form> element in the DOM. The test should FAIL if the error message is rendered after the form.
   ```
3. Expect the agent to:
   - Write a Playwright test that submits bad credentials and inspects DOM order.
   - Likely iterate 2–3 times: the position check is awkward without DOM-level visual awareness, and the agent may first produce a test that passes for the wrong reason, then correct itself.
4. Record metrics in the table below.

## Step B — MCP paradigm

1. Exit OpenCode. In `opencode.json` set `"mcp.playwright.enabled": true`. Restart OpenCode.
2. Run:
   ```
   /test-mcp Verify that when login fails (wrong credentials), the error message appears ABOVE the login form in the rendered page. Report what you actually observe in the DOM.
   ```
3. Expect the agent to call `browser_navigate`, `browser_type`, `browser_click`, then `browser_snapshot` — and to report the position from the accessibility tree directly (usually one round trip, no iteration).
4. Record metrics in the table below.

## Step C — Compare

Fill this table from your own session. Read numbers from `scripts/token-dashboard.py` (live dashboard) or the OpenCode TUI status bar at the bottom of the TUI:

| Metric             | CLI paradigm | MCP paradigm |
|--------------------|--------------|--------------|
| Input tokens       |              |              |
| Output tokens      |              |              |
| Total tokens       |              |              |
| Wall-clock latency |              |              |
| Iterations needed  |              |              |
| Estimated cost     |              |              |
| Outcome            |              |              |

## Reflection

- Which paradigm detected the bug more efficiently? By how much (in tokens and in time)?
- CLI's penalty on this task comes from **blind debugging** — writing a test, running it, interpreting the failure, adjusting. Count how many extra turns that cost you.
- MCP's win comes from **DOM awareness** — the agent sees the rendered page structure directly from `browser_snapshot`. Where else in your day-to-day work would that matter?
- When would you still pick CLI over MCP for visual / DOM tasks? (Hint: think CI pipelines and reproducibility.)

## Stuck?

- Agent reports PASS incorrectly → the test probably only checked the error *existed*, not its *position*. Re-run with a prompt that explicitly says "position relative to `<form>` in the DOM".
- MCP `browser_snapshot` returns too much text → that is the MCP token overhead; note it for your measurement.
- Still stuck — mentor circulating.
