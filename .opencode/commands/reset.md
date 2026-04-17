---
description: Session-hygiene reminder
agent: plan
---

Return exactly these lines:

1. Run `/compact` to shrink the current session's context, OR exit OpenCode (`/exit`) and restart for a true zero baseline.
2. Before restarting, toggle `mcp.playwright.enabled` in `opencode.json` to match the next paradigm — MCP servers only load at startup.

Do not modify files. Do not run commands.
