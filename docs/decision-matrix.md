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

## Cost intuition (measured)

Dry-run numbers captured on workshop day against `openai/gpt-5.4` (reasoning variant `high`), 2026-04-18, same Spring Boot login app as in this repo.

| | Round 1 — Happy path | Round 2 — Error + visual |
|---|---|---|
| CLI cost | $0.117 · 14.2 s last turn · 6 msgs | $0.160 · 1 m 42 s · 5 tool calls |
| MCP cost | $0.084 · 6.7 s last turn · 8 msgs | $0.129 · 5.7 s last turn · 7 msgs |
| Winner  | **MCP** (1.4× cheaper, 2.1× faster) | **MCP** (1.2× cheaper, 18× faster) |

On both rounds, MCP was cheaper AND faster. This contradicts the earlier-era rule-of-thumb ("CLI wins happy path because it skips MCP overhead"). With modern reasoning models, the overhead that matters most is **reasoning tokens**, not tool-catalog tokens. MCP short-circuits the reasoning required to plan a test file, making it cheaper even on trivial tasks.

Your numbers will differ with:
- Different model (`gpt-5.4-mini`, `claude-sonnet-4`, `gpt-4o`) — cheaper models shift the balance back toward CLI on simple tasks.
- Different reasoning effort (`minimal` / `low` / `medium` / `high`) — lower effort narrows the MCP lead.
- Different task complexity — pure DOM inspection favors MCP strongly; pure file surgery favors CLI.

The shape of the curve is what matters: **CLI is a line, MCP is a step function**. Absolute winner shifts with model + effort + task.

---

## Context hygiene (applies to both paradigms)

- Reset session after each task: fresh context → predictable token floor.
- Use `subtask: true` for side quests that shouldn't pollute the main context.
- Filter MCP tool catalog: enable only the subset of `browser_*` tools you'll actually use.
- `/compact` before any handoff — summarize, drop the raw tool outputs.

---

## TL;DR

> **MCP first for most tasks with modern reasoning models** — it's faster and often cheaper because reasoning tokens dominate tool-catalog overhead.
>
> **CLI when you need the artifact** — a reproducible test file that lives in your repo, runs in CI, and survives the model era.
>
> **Hybrid when discovery and verification live in the same workflow** — MCP to explore, CLI to capture the finding as a durable test.
