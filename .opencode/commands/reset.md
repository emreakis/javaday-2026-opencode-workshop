---
description: Reset the session for a clean measurement baseline
agent: plan
---

This is a session-hygiene helper. Respond with a short confirmation and the following reminder, then stop:

- Run `/compact` to summarize and shrink the current context, **or**
- Quit OpenCode (`/exit`) and start a new session with `opencode` to get a true zero-token baseline.
- Toggle the Playwright MCP server in `opencode.json` (`"enabled": true` for MCP paradigm, `false` for CLI paradigm) **before** starting the new session — MCP tool catalog only loads at startup.

Do not modify any files. Do not execute bash commands.
