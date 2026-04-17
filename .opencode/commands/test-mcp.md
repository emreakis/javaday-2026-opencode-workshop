---
description: Test via Playwright MCP (direct browser interaction, no test files)
agent: build
---

You are testing the Spring Boot app at `http://localhost:8080` using the **Playwright MCP** paradigm.

## Task

$ARGUMENTS

## Rules

1. Use the Playwright MCP tools directly: `browser_navigate`, `browser_snapshot`, `browser_type`, `browser_click`, `browser_wait_for`, etc.
2. Do **not** create test files under `playwright/tests/` — this paradigm is stateless, one-shot browser interaction.
3. Navigate, observe via `browser_snapshot`, and report what you actually see in the live DOM.
4. If the task involves verifying element positions (e.g. "error message above form"), determine position from the accessibility snapshot or element bounding boxes, not from reading the source file.
5. Never modify the Spring Boot app — the bugs flagged in `AGENTS.md` are intentional.
6. Report as:
   - Observation (what the DOM actually showed)
   - Verdict (requirement met / violated)
   - Supporting snapshot excerpt (the smallest relevant part)

## Measurement

After reporting, note how many MCP tool invocations you made. Token/cost capture happens externally.
