---
description: Test via Playwright CLI (writes a .spec.ts, runs it, reports)
agent: build
---

You are testing the Spring Boot app at `http://localhost:8080` using the **Playwright CLI** paradigm.

## Task

$ARGUMENTS

## Rules

1. Write a new Playwright test file under `playwright/tests/` using the naming convention `<feature>.spec.ts`.
2. The test must exercise the task described above against `http://localhost:8080`.
3. Execute the test with `cd playwright && npx playwright test <file> --reporter=line`.
4. If the test fails, inspect the failure, fix the test (not the app — the app bugs are intentional), and re-run. Stop after at most 3 iterations.
5. Never create a "fix" for the Spring Boot app itself. The bugs flagged in `AGENTS.md` must remain.
6. Report the final result as:
   - PASS / FAIL
   - One-sentence summary of observed behavior
   - The exact assertion that passed or failed

## Measurement

After reporting, briefly note how many tool calls you made and which files you created or modified. Do not attempt to read the session token count yourself — that is captured externally.
