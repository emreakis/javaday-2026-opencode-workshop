# Decision Matrix — CLI vs MCP vs Hybrid

Use this one-pager to decide, in under 30 seconds, whether to point your AI coding agent at a **CLI paradigm**, an **MCP paradigm**, or a **hybrid workflow**.

---

## The matrix

|                                      | **Linear task** (known steps)                            | **Exploratory task** (DOM / state discovery)             |
|--------------------------------------|----------------------------------------------------------|----------------------------------------------------------|
| **Verification only** (pass / fail)  | **CLI** — cheapest, fastest, reproducible.               | **MCP** — DOM awareness avoids blind-debug loops.        |
| **Diagnosis + iteration**            | **Hybrid** — CLI to scaffold, switch to MCP if flaky.    | **MCP** — single-pass inspection, far fewer turns.       |

---

## CLI wins when

- The target behavior is **well-known** (success/failure criterion is a string match, a redirect URL, an HTTP code).
- You need the output to live in your repo as a **reproducible test** (CI pipeline, regression suite).
- The task has **few round trips** — fewer model turns = less token accumulation.
- The tool you need is already a **well-scoped CLI** (`npx playwright test`, `curl`, `jq`, `kubectl`).

**Caution:** CLI is terrible at "I need to see the DOM to know what to do next." You'll burn tokens on screenshots, stack traces, and blind guesses.

## MCP wins when

- The task is **perception-heavy** — the agent must observe rendered state before acting.
- You need **single-pass diagnosis** rather than a persistent test artifact.
- The cost of a debug loop (3 iterations × 4-5k tokens each) would exceed MCP's tool-catalog overhead.
- The task surface is **stable** — MCP's tool definitions don't change mid-session.

**Caution:** MCP pays a fixed ~3 kB tool-catalog cost per session on startup. For tiny tasks this is pure overhead.

## Hybrid wins when

- **Discovery → verification** flow: MCP to explore a page, then emit a CLI test that encodes the finding.
- You're onboarding: first interaction uses MCP to map the DOM; subsequent runs use the generated CLI test.
- You toggle MCP **per session** via `opencode.json` — don't leave it always-on or always-off.

---

## Routing rules of thumb

1. **If the success criterion is a redirect, a status code, or a string in HTML** → CLI.
2. **If the success criterion involves rendered layout, element position, or dynamic behavior** → MCP.
3. **If you don't know yet** → MCP for round 1, CLI after.
4. **If the task will repeat 5+ times in CI** → CLI (reproducibility beats per-run savings).
5. **If the task is one-off exploration** → MCP (no CI value to gain).

---

## Cost intuition (observed in workshop dry runs)

| | Round 1 — Happy path | Round 2 — Error + visual |
|---|---|---|
| CLI cost | ~$0.02 · 18 s | ~$0.12 · 75 s (3 iterations) |
| MCP cost | ~$0.05 · 12 s | ~$0.07 · 30 s (one pass) |
| Winner | **CLI** (2.5× cheaper) | **MCP** (1.7× cheaper, 2.5× faster) |

Your own numbers will differ. The shape of the curve is what matters: **CLI is a line, MCP is a step function**.

---

## Context hygiene (applies to both paradigms)

- Reset session after each task: fresh context → predictable token floor.
- Use `subtask: true` for side quests that shouldn't pollute the main context.
- Filter MCP tool catalog: enable only the subset of `browser_*` tools you'll actually use.
- `/compact` before any handoff — summarize, drop the raw tool outputs.

---

## TL;DR

> **CLI by default. Switch to MCP the moment your agent starts guessing about the DOM. Hybrid when discovery and verification live in the same workflow.**
