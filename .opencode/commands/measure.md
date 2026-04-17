---
description: Summarize the last task's tokens and cost
agent: plan
---

Return this table for the last completed task in the current session:

| Metric | Value |
|---|---|
| Input tokens | … |
| Output tokens | … |
| Reasoning tokens | … |
| Total tokens | … |
| Latency (s) | … |
| Cost (USD) | … |
| Paradigm | CLI or MCP |
| Outcome | PASS or FAIL |

If a value is unavailable from session context, write `—` in that cell and add one line after the table: `Run \`python scripts/token-dashboard.py\` for precise figures.`

Do not read or modify files. Do not run commands.
