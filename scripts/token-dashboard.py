#!/usr/bin/env python3
"""
Live token usage dashboard for the JavaDay 2026 OpenCode workshop.

Reads OpenCode's SQLite store at ~/.local/share/opencode/opencode.db and
shows aggregate token / cost / latency for the current project, refreshing
every 2 seconds. Designed for projector visibility during live demos.

Usage:
    python scripts/token-dashboard.py                    # filter to current dir
    python scripts/token-dashboard.py --project ''       # all projects
    python scripts/token-dashboard.py --project /path    # specific project
    python scripts/token-dashboard.py --refresh 1        # faster refresh
    python scripts/token-dashboard.py --baseline         # start at zero, show delta only
"""
from __future__ import annotations

import argparse
import json
import os
import sqlite3
import sys
import time
from pathlib import Path

DB_DEFAULT = Path.home() / ".local" / "share" / "opencode" / "opencode.db"

# ANSI codes — workshop brand-aware.
C_RESET = "\033[0m"
C_DIM = "\033[2m"
C_BOLD = "\033[1m"
C_PRIMARY = "\033[38;5;99m"       # ~#5D5DFD purple
C_SUCCESS = "\033[38;5;114m"      # soft green
C_WARN = "\033[38;5;214m"         # amber
C_MUTED = "\033[38;5;244m"        # grey


def clear_screen() -> None:
    # ANSI reset cursor + clear screen — works on Windows 10+ terminals with
    # VT support (cmd, PowerShell, Windows Terminal, Git Bash all OK).
    sys.stdout.write("\033[2J\033[H")
    sys.stdout.flush()


def fmt_num(n) -> str:
    if n is None:
        return "-"
    if isinstance(n, float) and n != int(n):
        return f"{n:,.4f}"
    n = int(n)
    if n >= 1_000_000:
        return f"{n/1_000_000:.2f}M"
    if n >= 1_000:
        return f"{n/1_000:.1f}k"
    return f"{n:,}"


def fmt_cost(c) -> str:
    if c is None:
        return "$-"
    return f"${c:.4f}"


def fmt_duration(ms) -> str:
    if not ms:
        return "-"
    s = ms / 1000
    if s < 60:
        return f"{s:.1f}s"
    return f"{int(s//60)}m{int(s%60):02d}s"


def query_messages(db_path: Path, project_filter):
    """Return parsed assistant messages, optionally filtered by path.cwd."""
    conn = sqlite3.connect(f"file:{db_path}?mode=ro&immutable=0", uri=True)
    cur = conn.cursor()
    cur.execute(
        "SELECT id, session_id, time_created, time_updated, data "
        "FROM message ORDER BY time_updated DESC LIMIT 2000"
    )
    rows = []
    for mid, sid, tc, tu, data in cur.fetchall():
        try:
            obj = json.loads(data)
        except Exception:
            continue
        if obj.get("role") != "assistant":
            continue
        cwd = (obj.get("path") or {}).get("cwd", "")
        if project_filter and project_filter.lower() not in cwd.lower():
            continue
        tokens = obj.get("tokens") or {}
        cache = tokens.get("cache") or {}
        rows.append({
            "id": mid,
            "session_id": sid,
            "time_created": tc,
            "time_updated": tu,
            "time_completed": (obj.get("time") or {}).get("completed"),
            "cost": obj.get("cost") or 0,
            "input": tokens.get("input") or 0,
            "output": tokens.get("output") or 0,
            "reasoning": tokens.get("reasoning") or 0,
            "cache_read": cache.get("read") or 0,
            "cache_write": cache.get("write") or 0,
            "total": tokens.get("total") or 0,
            "model": obj.get("modelID", "?"),
            "provider": obj.get("providerID", "?"),
            "cwd": cwd,
        })
    conn.close()
    return rows


def aggregate(messages):
    sessions = {}
    totals = dict(cost=0.0, input=0, output=0, reasoning=0,
                  cache_read=0, cache_write=0, total=0, count=0)
    for m in messages:
        totals["cost"] += m["cost"]
        totals["input"] += m["input"]
        totals["output"] += m["output"]
        totals["reasoning"] += m["reasoning"]
        totals["cache_read"] += m["cache_read"]
        totals["cache_write"] += m["cache_write"]
        totals["total"] += m["total"]
        totals["count"] += 1
        sessions[m["session_id"]] = True
    totals["sessions"] = len(sessions)
    return totals


def latest_session(messages):
    if not messages:
        return None
    latest_sid = messages[0]["session_id"]
    rows = [m for m in messages if m["session_id"] == latest_sid]
    agg = aggregate(rows)
    last = rows[0]
    agg["session_id"] = latest_sid
    agg["last_model"] = last["model"]
    agg["last_provider"] = last["provider"]
    agg["last_latency_ms"] = (last["time_completed"] or last["time_updated"]) - last["time_created"]
    agg["last_cost"] = last["cost"]
    agg["last_total"] = last["total"]
    return agg


def render(totals, session, baseline, project, refresh_s):
    width = 64
    bar = "-" * width

    def row(label, val, color=C_RESET):
        return f"  {C_MUTED}{label:<28}{C_RESET} {color}{val:>30}{C_RESET}"

    out = []
    title = "TOKEN DASHBOARD"
    proj_lbl = project or "(all projects)"
    header = f"{title}  |  {proj_lbl}"
    out.append(f"{C_PRIMARY}{C_BOLD}+{bar}+{C_RESET}")
    out.append(f"{C_PRIMARY}{C_BOLD}| {header:<{width-2}} |{C_RESET}")
    out.append(f"{C_PRIMARY}{C_BOLD}+{bar}+{C_RESET}")
    out.append("")

    def delta(field, t=totals, b=baseline):
        if b is None:
            return t.get(field, 0)
        return t.get(field, 0) - b.get(field, 0)

    c_in = delta("input")
    c_out = delta("output")
    c_total = delta("total")
    c_cost = delta("cost")
    c_cache_r = delta("cache_read")
    c_cache_w = delta("cache_write")
    c_count = delta("count")

    mode_tag = "SINCE BASELINE" if baseline else "ALL-TIME for project"
    out.append(f"  {C_BOLD}{mode_tag}{C_RESET}")
    out.append(f"  {C_MUTED}{'-' * (width - 2)}{C_RESET}")
    out.append(row("Messages", fmt_num(c_count), C_PRIMARY))
    out.append(row("Input tokens", fmt_num(c_in), C_SUCCESS))
    out.append(row("Output tokens", fmt_num(c_out), C_SUCCESS))
    out.append(row("Total tokens", f"{C_BOLD}{fmt_num(c_total)}{C_RESET}", C_WARN))
    out.append(row("Cache read", fmt_num(c_cache_r), C_MUTED))
    out.append(row("Cache write", fmt_num(c_cache_w), C_MUTED))
    out.append(row("Cost (USD)", f"{C_BOLD}{fmt_cost(c_cost)}{C_RESET}", C_WARN))
    out.append("")

    if session:
        sid_short = session["session_id"][-8:]
        model_full = f"{session['last_provider']}/{session['last_model']}"
        out.append(f"  {C_BOLD}CURRENT SESSION{C_RESET} {C_MUTED}({sid_short}){C_RESET}")
        out.append(f"  {C_MUTED}{'-' * (width - 2)}{C_RESET}")
        out.append(row("Model", model_full, C_PRIMARY))
        out.append(row("Messages in session", fmt_num(session["count"]), C_RESET))
        out.append(row("Session input", fmt_num(session["input"]), C_RESET))
        out.append(row("Session output", fmt_num(session["output"]), C_RESET))
        out.append(row("Session cost", fmt_cost(session["cost"]), C_RESET))
        out.append(row("Last message tokens", fmt_num(session["last_total"]), C_SUCCESS))
        out.append(row("Last message cost", fmt_cost(session["last_cost"]), C_SUCCESS))
        out.append(row("Last message latency", fmt_duration(session["last_latency_ms"]), C_SUCCESS))
    else:
        out.append(f"  {C_MUTED}(no assistant messages yet for this project){C_RESET}")
    out.append("")

    ts = time.strftime("%H:%M:%S")
    bl_hint = "baseline active" if baseline else "--baseline to reset"
    hint = f"{C_MUTED}refresh {refresh_s}s | Ctrl+C to quit | {bl_hint} | {ts}{C_RESET}"
    out.append(f"  {hint}")

    print("\n".join(out))


def main():
    parser = argparse.ArgumentParser(description="Live token dashboard for OpenCode workshop.")
    parser.add_argument("--db", default=str(DB_DEFAULT),
                        help=f"Path to opencode.db (default: {DB_DEFAULT})")
    parser.add_argument("--project", default=None,
                        help="Filter messages whose path.cwd contains this string. "
                             "Default: current working directory. Pass '' for all projects.")
    parser.add_argument("--refresh", type=int, default=2,
                        help="Refresh interval in seconds (default 2).")
    parser.add_argument("--baseline", action="store_true",
                        help="Snapshot current totals at start; display deltas only "
                             "(useful for per-round demo measurements).")
    args = parser.parse_args()

    db_path = Path(args.db)
    if not db_path.exists():
        sys.stderr.write(f"opencode.db not found at {db_path}\n")
        return 1

    if args.project is None:
        project = os.getcwd()
    elif args.project == "":
        project = None
    else:
        project = args.project

    baseline = None
    try:
        while True:
            messages = query_messages(db_path, project)
            totals = aggregate(messages)
            session = latest_session(messages)

            if args.baseline and baseline is None:
                baseline = dict(totals)

            clear_screen()
            render(totals, session, baseline, project or "", args.refresh)
            time.sleep(args.refresh)
    except KeyboardInterrupt:
        print()
        return 0


if __name__ == "__main__":
    sys.exit(main())
