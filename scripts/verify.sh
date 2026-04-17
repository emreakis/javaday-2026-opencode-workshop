#!/usr/bin/env bash
# Verify that this machine is ready for the JavaDay 2026 OpenCode workshop.
# Runs 7 checks, prints [OK] / [FAIL] per check, exits 1 on any failure.
set -u

PASS=0
FAIL=0

report() {
    local label="$1"
    local ok="$2"
    local detail="${3:-}"
    if [[ "$ok" == "1" ]]; then
        printf '[OK]   %-22s %s\n' "$label" "$detail"
        PASS=$((PASS + 1))
    else
        printf '[FAIL] %-22s %s\n' "$label" "$detail"
        FAIL=$((FAIL + 1))
    fi
}

# Resolve the repo root (this script lives in scripts/).
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# 1. Node.js >= 18
if command -v node >/dev/null 2>&1; then
    NODE_VER="$(node --version 2>/dev/null | sed 's/^v//')"
    NODE_MAJOR="${NODE_VER%%.*}"
    if [[ "${NODE_MAJOR:-0}" -ge 18 ]] 2>/dev/null; then
        report 'Node.js 18+' 1 "v$NODE_VER"
    else
        report 'Node.js 18+' 0 "found v$NODE_VER, need v18+"
    fi
else
    report 'Node.js 18+' 0 'node not found on PATH'
fi

# 2. Java >= 21
if command -v java >/dev/null 2>&1; then
    JAVA_RAW="$(java -version 2>&1 | head -1)"
    JAVA_VER="$(printf '%s' "$JAVA_RAW" | sed -E 's/.*version "([^"]+)".*/\1/')"
    JAVA_MAJOR="${JAVA_VER%%.*}"
    if [[ "$JAVA_MAJOR" == "1" ]]; then
        JAVA_MAJOR="$(printf '%s' "$JAVA_VER" | cut -d. -f2)"
    fi
    if [[ "${JAVA_MAJOR:-0}" -ge 21 ]] 2>/dev/null; then
        report 'Java 21+' 1 "$JAVA_VER"
    else
        report 'Java 21+' 0 "found $JAVA_VER, need 21+"
    fi
else
    report 'Java 21+' 0 'java not found on PATH'
fi

# 3. Git
if command -v git >/dev/null 2>&1; then
    report 'Git' 1 "$(git --version | awk '{print $3}')"
else
    report 'Git' 0 'git not found on PATH'
fi

# 4. OpenCode
if command -v opencode >/dev/null 2>&1; then
    OC_VER="$(opencode --version 2>/dev/null | head -1 | tr -d '[:space:]')"
    report 'OpenCode' 1 "$OC_VER"
else
    report 'OpenCode' 0 'opencode not found on PATH — run `npm i -g opencode-ai@latest`'
fi

# 5. OpenAI credential — env var OR opencode auth.json (either works at runtime)
if [[ -n "${OPENAI_API_KEY:-}" ]]; then
    report 'OpenAI credential' 1 'OPENAI_API_KEY set'
elif command -v opencode >/dev/null 2>&1 && opencode auth list 2>/dev/null | grep -qiE 'openai'; then
    report 'OpenAI credential' 1 'stored via opencode auth login'
else
    report 'OpenAI credential' 0 'set OPENAI_API_KEY or run `opencode auth login`'
fi

# 6. Playwright installed (package + chromium browser)
PW_BIN_SH="$REPO_ROOT/playwright/node_modules/.bin/playwright"
PW_BIN_CMD="$REPO_ROOT/playwright/node_modules/.bin/playwright.cmd"
if [[ -f "$PW_BIN_SH" || -f "$PW_BIN_CMD" ]]; then
    PW_OK=1
else
    PW_OK=0
fi

case "$(uname -s)" in
    Linux*)                 CHROME_DIR="$HOME/.cache/ms-playwright" ;;
    Darwin*)                CHROME_DIR="$HOME/Library/Caches/ms-playwright" ;;
    # Git Bash / MSYS / Cygwin: use $HOME (forward-slash path) rather than
    # $LOCALAPPDATA (backslash path breaks bash glob matching below).
    MINGW*|MSYS*|CYGWIN*)   CHROME_DIR="$HOME/AppData/Local/ms-playwright" ;;
    *)                      CHROME_DIR="$HOME/.cache/ms-playwright" ;;
esac

CHROME_OK=0
if [[ -d "$CHROME_DIR" ]] && compgen -G "$CHROME_DIR/chromium-*" >/dev/null; then
    CHROME_OK=1
fi

if [[ "$PW_OK" == "1" && "$CHROME_OK" == "1" ]]; then
    report 'Playwright' 1 'lib + chromium OK'
elif [[ "$PW_OK" == "0" ]]; then
    report 'Playwright' 0 'run `cd playwright && npm install`'
else
    report 'Playwright' 0 'chromium missing — run `cd playwright && npx playwright install chromium`'
fi

# 7. Spring app compiles (fast: skip tests, quiet output)
if (cd "$REPO_ROOT" && ./mvnw -q -DskipTests compile >/dev/null 2>&1); then
    report 'Spring app compiles' 1
else
    report 'Spring app compiles' 0 '`./mvnw compile` failed — check Java version or pom.xml'
fi

echo
if [[ "$FAIL" -eq 0 ]]; then
    echo "All $PASS checks passed. You're ready for the workshop."
    exit 0
else
    echo "$FAIL of $((PASS + FAIL)) checks failed. See docs/troubleshooting.md."
    exit 1
fi
