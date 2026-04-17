---
description: Write and run one Playwright CLI test
agent: build
---

Task: $ARGUMENTS

## Rules

- Execute this task yourself. Do not dispatch to subagents — do not use the `task` tool.
- Create the test at `playwright/tests/<kebab-feature>.spec.ts`.
- Run it with `cd playwright && npx playwright test <file> --reporter=line`.
- Execute the test exactly once. If it fails, report the failure; do not retry, do not modify the test and re-run.
- Do not read files under `src/` unless the task explicitly requires it.

## Output

Return exactly these three lines and nothing else:

```
VERDICT: PASS | FAIL
OBSERVATION: <one sentence describing what the test showed>
ASSERTION: <the assertion that determined the verdict>
```
