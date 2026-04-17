---
description: Summarize last task's token usage, latency, and cost
agent: plan
---

Summarize the **last completed task** in this session:

1. **Input tokens** used (sum across all model calls in the task)
2. **Output tokens** generated
3. **Total tokens** (input + output)
4. **Wall-clock latency** from task start to final reply
5. **Estimated cost in USD** assuming OpenAI `gpt-5.4` pricing (input / output rates from the current OpenAI pricing page)
6. **Paradigm used** — CLI or MCP
7. **Outcome** — PASS / FAIL / INCONCLUSIVE

Format the answer as a single compact table. Do not attempt to modify files or run commands; this is a read-only summary.

If the token numbers are not available from the session context, state that explicitly and refer the user to the bundled live dashboard (`python scripts/token-dashboard.py`) or the OpenCode TUI status bar.
