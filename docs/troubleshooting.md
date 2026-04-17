# Troubleshooting

Common errors before and during the workshop. One-line fixes first, longer explanations if needed.

---

## Pre-workshop setup issues

### `opencode: command not found`

- Restart your terminal (PATH isn't reloaded until then).
- Confirm npm's global bin is on PATH: `npm root -g` prints the dir; its parent should be on PATH.
- Windows: sign out and back in, or add `%APPDATA%\npm` to PATH manually.

### `opencode --version` prints an older version than 1.4.6

```
npm i -g opencode-ai@latest
```

Then restart your terminal.

### `OPENAI_API_KEY not set` (even after export)

- `export OPENAI_API_KEY="..."` only persists for the current shell. Add it to your shell profile (`~/.zshrc`, `~/.bashrc`).
- On Windows PowerShell, `$env:OPENAI_API_KEY = "..."` is session-only; use `[System.Environment]::SetEnvironmentVariable(...)` with `"User"` scope for persistence, then restart the terminal.
- Confirm: `echo $OPENAI_API_KEY` (Linux/macOS) or `echo $env:OPENAI_API_KEY` (Windows).

### `npm install` in `playwright/` hangs or fails behind a corporate proxy

```
npm config set proxy http://your-proxy:port
npm config set https-proxy http://your-proxy:port
```

Or use the venue wifi / a mobile hotspot for the install.

### `npx playwright install chromium` fails

Try the Linux-style variant (downloads OS deps along with the browser):

```
npx playwright install --with-deps chromium
```

On Windows, `--with-deps` is a no-op but the plain form should still work.

### Spring Boot won't start — port 8080 is already in use

Find the culprit:

- **Linux/macOS:** `lsof -i :8080`
- **Windows PowerShell:** `Get-NetTCPConnection -LocalPort 8080`
- **Windows cmd / Git Bash:** `netstat -ano | findstr :8080`

Kill it, or change the port in `src/main/resources/application.yml`:

```yaml
server:
  port: 8081
```

### Spring Boot won't start — `UnsupportedClassVersionError` or similar

You're running an older Java. Run `java --version` — it must be 21 or higher.

---

## Workshop-day issues

### OpenCode TUI won't start

- Run with verbose logging: `opencode --log-level debug`.
- Check `~/.config/opencode/config.json` for a malformed global config.
- Verify `opencode.json` in the repo root is valid JSON (`npx jsonlint opencode.json`).

### Agent hangs / freezes mid-task

- `Ctrl+C` to abort the current turn.
- Try `/compact` to summarize context, then retry.
- If the issue persists, `/exit` and start a fresh session.

### Model rate-limited or auth failure

- Check OpenAI dashboard for remaining credit.
- Swap to a backup key: `export OPENAI_API_KEY=sk-...` and restart OpenCode.
- If `gpt-5.4` is briefly unavailable, OpenCode will surface the OpenAI error directly; wait 30 seconds and retry.

### MCP tools not appearing (`browser_navigate` etc. not callable)

- Confirm `opencode.json` has `"mcp.playwright.enabled": true`.
- MCP servers load **at session startup** — you must restart OpenCode after toggling the flag.
- Verify Playwright MCP is reachable: `npx @playwright/mcp@latest --help` in a separate terminal.

### Playwright test can't reach the Spring app

- The Spring app must be running in a separate terminal (`./mvnw spring-boot:run`).
- Confirm with `curl http://localhost:8080/login` — expect HTTP 200.
- If the test uses a different port, align `WORKSHOP_BASE_URL` or `playwright.config.ts`.

### Agent reports a test passed but the bug is obvious

The test likely checked the wrong thing (e.g. "error element exists" instead of "error element is positioned above form"). Re-run the command with a more specific prompt:

```
/test-cli Verify that the error message element appears BEFORE the <form> element in the DOM tree, not after it.
```

### Token dashboard shows no activity

The workshop uses `scripts/token-dashboard.py` — a small Python script that reads OpenCode's SQLite store (`~/.local/share/opencode/opencode.db`) directly and refreshes every 2 seconds.

Run it in a dedicated terminal while demoing:
```
python scripts/token-dashboard.py                  # filter to current project
python scripts/token-dashboard.py --baseline       # zero out; show per-round delta
python scripts/token-dashboard.py --project ''     # all projects, all time
```

If the dashboard shows `(no assistant messages yet for this project)`:
- You haven't run anything in OpenCode from this directory yet — the filter matches `path.cwd` substring against the working directory. Run a turn and refresh.
- Or pass `--project ''` to disable the project filter.

If the dashboard exits immediately with `opencode.db not found`:
- OpenCode has not been launched yet on this machine, so the SQLite store doesn't exist. Start `opencode` once, then re-run the dashboard.

Alternative: read input/output token counts from the OpenCode TUI status bar directly after each turn, or run `opencode stats --project "" --days 1` for a snapshot without the live refresh.

Note: `ocsight` (third-party OSS dashboard) expects the pre-SQLite file-based session layout and does not work with OpenCode ≥ 1.4.x. Use the bundled `token-dashboard.py` instead.

### "Test files missing" on `npx playwright test`

`playwright/tests/` only contains `.gitkeep` by default — the agent creates tests as it works. Run `/test-cli` to generate one.

---

## Still stuck?

- Open a [GitHub issue](https://github.com/backendguru/javaday-2026-opencode-workshop/issues).
- Mail `emre@backendguru.com`.
- During the workshop, raise your hand — a mentor is circulating.
