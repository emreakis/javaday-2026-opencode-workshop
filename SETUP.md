# Pre-Workshop Setup

**Workshop:** Stop Burning Tokens — JavaDay İstanbul 2026
**When:** April 18, 2026 · 15:40–17:00
**Where:** Elite World Grand Küçükyalı Hotel

## Why set up now?

The workshop has a 17-minute hands-on lab. That time is for learning, not installing. Please complete the steps below **before you arrive**.

Estimated total time: 30 minutes (including downloads).

---

## Requirements

- OS: Windows 10/11, macOS 12+, or Linux (Ubuntu 22.04+)
- RAM: 8 GB+ (16 GB recommended)
- Disk: 3 GB free
- Internet: stable connection at the venue

---

## Step 1 — Core tools (10 min)

### Node.js 18+

```
node --version
```

Install if missing:

- **Windows:** `winget install OpenJS.NodeJS.LTS`
- **macOS:** `brew install node`
- **Linux:** `sudo apt install nodejs npm`

### Git

```
git --version
```

### Java 21

```
java --version
```

Install if missing:

- **Windows:** `winget install EclipseAdoptium.Temurin.21.JDK`
- **macOS:** `brew install openjdk@21`
- **Linux:** `sudo apt install openjdk-21-jdk`

---

## Step 2 — OpenCode CLI (2 min)

```
npm i -g opencode-ai@latest
opencode --version
```

We recommend OpenCode **1.4.6 or later**. Earlier versions may miss commands used in the demo.

If `opencode` is not found after install:

- Restart your terminal.
- Check that npm's global bin directory is on your PATH.

---

## Step 3 — OpenAI API key (5 min)

You need a valid OpenAI API key with access to `gpt-5.4`.

- Get one at: https://platform.openai.com/api-keys
- $2–3 of credit is sufficient for the workshop.
- New accounts typically receive $5 free credit.

Set it in your environment, OR (recommended) store it inside OpenCode via `opencode auth login` so the key never touches your shell history or env:

```
opencode auth login
# select: openai → Manually enter API Key → paste sk-...
opencode auth list      # confirm an "openai api" entry appears
```

If you prefer the env var route:

```
# Linux / macOS
export OPENAI_API_KEY="sk-..."

# Windows PowerShell (current session)
$env:OPENAI_API_KEY = "sk-..."

# Windows PowerShell (persistent)
[System.Environment]::SetEnvironmentVariable("OPENAI_API_KEY", "sk-...", "User")
```

## Reasoning effort (optional but recommended)

OpenAI's `gpt-5.4` ships with several reasoning-effort variants: `minimal`, `low`, `medium`, `high` (default), `xhigh`. For consistent workshop numbers, pick **`medium`** once inside OpenCode via the `/model` picker (or press the model-picker hotkey shown in the TUI footer). This setting is session-scoped, so re-pick after every `opencode` restart.

---

## Step 4 — Clone the repo (3 min)

```
git clone https://github.com/emreakis/javaday-2026-opencode-workshop.git
cd javaday-2026-opencode-workshop
git checkout v1.0-workshop
```

---

## Step 5 — Install Playwright (5 min)

```
cd playwright
npm install
npx playwright install chromium
cd ..
```

The Chromium download is ~200 MB. On slow connections, this can take 5–10 minutes.

---

## Step 6 — Test the Spring Boot app (3 min)

```
# Windows
.\mvnw.cmd spring-boot:run

# Linux / macOS
./mvnw spring-boot:run
```

Open `http://localhost:8080`. Log in with `admin` / `password123`. You should land on a dashboard. Press `Ctrl+C` to stop.

---

## Step 7 — Verify (1 min)

```
# Windows
.\scripts\verify.ps1

# Linux / macOS
./scripts/verify.sh
```

Expected output (versions may vary — the script shows what you have):

```
[OK]   Node.js 18+            v20.x.x
[OK]   Java 21+               21
[OK]   Git                    2.45.0
[OK]   OpenCode               1.4.6
[OK]   OPENAI_API_KEY         set
[OK]   Playwright             lib + chromium OK
[OK]   Spring app compiles

All 7 checks passed. You're ready for the workshop.
```

If any line says `[FAIL]`, fix that step and re-run. See [docs/troubleshooting.md](./docs/troubleshooting.md) for common issues.

---

## Optional — live token dashboard

During the hands-on lab you can watch token usage / cost / latency update in real time via a small Python script bundled with the repo:

```
python scripts/token-dashboard.py --baseline
```

Requirements: Python 3.8+ (stdlib only, no extra installs). The dashboard reads OpenCode's local SQLite store and filters to the current project automatically. `--baseline` snapshots the current totals at launch so each round shows a clean delta from zero.

If you don't have Python, fall back to reading token counts from the OpenCode TUI status bar at the bottom of the TUI after each turn — same information, just less visually prominent.

---

## Workshop day checklist

- [ ] Laptop charged above 80%
- [ ] HDMI / USB-C adapter if you have one (in case you pair with a neighbor)
- [ ] Stable internet (mobile hotspot as backup)
- [ ] All terminals closed — arrive with a clean environment

---

## Troubleshooting

Full guide: [docs/troubleshooting.md](./docs/troubleshooting.md).

Quick fixes:

- `opencode: command not found` → restart terminal, check PATH.
- `OPENAI_API_KEY not set` → re-export and restart your terminal.
- `Playwright install fails` → try `npx playwright install --with-deps chromium`.
- `Spring app won't start` → check port 8080 is free, confirm Java 21.

Still stuck?

- [GitHub Issues](https://github.com/emreakis/javaday-2026-opencode-workshop/issues)
- `emre@backendguru.com`

---

## A note on local LLMs

This workshop uses cloud models (OpenAI `gpt-5.4`) only. Privacy-first offline setup with local models (Ollama) is covered in depth in the 6-week course at [backendguru.com](https://backendguru.com).
