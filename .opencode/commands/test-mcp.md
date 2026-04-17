---
description: Observe the live app via Playwright MCP tools
agent: build
---

Task: $ARGUMENTS

## Rules

- Execute this task yourself. Do not dispatch to subagents — do not use the `task` tool.
- Use Playwright MCP tools only. Do not create files. Do not read files under `src/`.
- For position or visibility questions, determine the answer from `browser_snapshot` accessibility tree or element bounding boxes — never by inspecting source templates.
- Single pass. Do not repeat an interaction to "confirm" once you have the snapshot.

## Output

Return exactly these three lines and nothing else:

```
VERDICT: met | violated
OBSERVATION: <what the DOM actually showed>
EVIDENCE: <shortest relevant snapshot excerpt, max 5 lines>
```
