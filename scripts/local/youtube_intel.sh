#!/usr/bin/env bash
# youtube_intel.sh — weekly YouTube/market intel, run LOCALLY (home IP: transcripts work).
# Scheduled Saturday 23:00 by scripts/local/install.sh (launchd on macOS, cron on Linux).
#
#   1. sync repo to origin/main
#   2. intel_monitor check -> fetch ALL transcripts directly -> re-check (now with transcripts)
#   3. headless `claude -p` writes RESEARCH-LOG + report
#      -> on usage limit / interruption: wait for the reset, then `claude --resume` the same session,
#         until the report exists (max MAX_ATTEMPTS, default 12)
#   4. update timestamps, commit, push to main
# Idempotent: if today's report is already on main, it exits immediately.
#
# Manual run:  bash scripts/local/youtube_intel.sh          (DATE override: INTEL_DATE=2026-12-26)
# Test only :  bash scripts/local/youtube_intel.sh --test   (5 videos, no Claude, no push)
set -uo pipefail
REPO="${REGIME_TRADER_DIR:-$HOME/regime-trader-transcripts}"
cd "$REPO" || exit 1
VENV="$REPO/.venv-transcripts"; PY="$VENV/bin/python"
CLAUDE_BIN="${CLAUDE_BIN:-$(command -v claude || echo "$HOME/.local/bin/claude")}"
MAX_ATTEMPTS="${MAX_ATTEMPTS:-12}"
DATE="${INTEL_DATE:-$(date +%Y-%m-%d)}"
WORK="$REPO/.local-run"; mkdir -p "$WORK"
# keep the Mac awake while running
if [ "$(uname)" = "Darwin" ] && [ -z "${CAFFEINATED:-}" ] && command -v caffeinate >/dev/null; then
  CAFFEINATED=1 exec caffeinate -i "$0" "$@"
fi
LOG="$HOME/Library/Logs/regime-trader-youtube-intel.log"
[ -d "$HOME/Library/Logs" ] || LOG="$HOME/.regime-trader-youtube-intel.log"
[ -t 1 ] || exec >>"$LOG" 2>&1
echo "=== $(date '+%F %T') youtube intel DATE=$DATE ==="


# single instance
LOCK="$WORK/lock"
if ! mkdir "$LOCK" 2>/dev/null; then
  if [ -n "$(find "$LOCK" -mmin +1440 2>/dev/null)" ]; then rm -rf "$LOCK"; mkdir "$LOCK"; else echo "already running"; exit 0; fi
fi
trap 'rm -rf "$LOCK"' EXIT

sync_main() { git fetch -q origin main && git checkout -q main && git reset -q --hard origin/main; }
sync_main || { echo "git sync failed"; exit 1; }
"$VENV/bin/pip" install -q "youtube-transcript-api>=1.2" requests "feedparser>=6.0" >/dev/null 2>&1

# ---------------------------------------------------------------- test mode
if [ "${1:-}" = "--test" ]; then
  "$PY" - <<'EOF'
import sys, re, time; sys.path.insert(0, "scripts")
import feedparser, transcript_client as tc
wl = open("memory/intel-watchlist.md", encoding="utf-8").read()
ids = list(dict.fromkeys(re.findall(r"UC[0-9A-Za-z_-]{22}", wl)))[:5]
api = tc.build_api(); ok = 0
for n, cid in enumerate(ids):
    if n: time.sleep(10)  # YouTube rate-limits bursts (RequestBlocked) even on a home IP
    f = feedparser.parse(f"https://www.youtube.com/feeds/videos.xml?channel_id={cid}")
    if not f.entries: print(f"-- {cid}: feed empty"); continue
    e = f.entries[0]; vid = e.yt_videoid
    lang = "FR" if re.search(r"[éèêàçù]|\b(le|la|les|des|une?|pour|avec)\b", e.title, re.I) else "EN"
    text, status = tc.fetch_transcript(api, vid, lang)
    ok += status == "ok"
    print(f"{status:12s} {f.feed.get('title','?')[:28]:28s} {vid} {lang} {len(text or '')} chars | {(text or '')[:80]!r}")
    if status == "blocked":
        print("rate-limited by YouTube -> stop (wait ~30 min, nothing else fetching, then re-run --test)"); break
print(f"RESULT: {ok}/{len(ids)} transcripts OK")
EOF
  exit 0
fi

DONE() { [ -f "reports/$DATE-youtube-intel.md" ] && grep -q "^## $DATE — YouTube Intel" memory/RESEARCH-LOG.md; }
if DONE; then echo "report for $DATE already on main — nothing to do"; exit 0; fi

# ---------------------------------------------------------------- 1. data
"$PY" scripts/intel_monitor.py --mode check --bot regime > "$WORK/intel.json" 2>"$WORK/check1.log" || { tail "$WORK/check1.log"; exit 1; }
# fetch transcripts; if YouTube rate-limits us, wait and retry (up to 3 rounds)
for round in 1 2 3; do
  "$PY" scripts/fetch_transcripts.py --limit 0 --delay 10 || echo "fetch_transcripts had errors (continuing)"
  grep -q '"last_error": "blocked"' memory/transcript-queue.json || break
  [ "$round" -lt 3 ] && { echo "transcripts rate-limited - retry in 20 min (round $round)"; sleep 1200; }
done
"$PY" scripts/intel_monitor.py --mode check --bot regime > "$WORK/intel.json" 2>"$WORK/check2.log" || { tail "$WORK/check2.log"; exit 1; }
"$PY" scripts/local/intel_digest.py "$WORK/intel.json" "$WORK/digest.md"
NEW=$("$PY" -c "import json;print(len(json.load(open('$WORK/intel.json'))['new_items']))")

if [ "$NEW" = "0" ]; then
  printf '\n## %s — YouTube Intel\nNo new videos.\n' "$DATE" >> memory/RESEARCH-LOG.md
else
  # ------------------------------------------------------------ 2. Claude, with auto-resume
  [ -x "$CLAUDE_BIN" ] || { echo "claude CLI not found ($CLAUDE_BIN)"; exit 1; }
  PROMPT=$(sed -e "s|{{DATE}}|$DATE|g" -e "s|{{DIGEST}}|.local-run/digest.md|g" routines/youtube-intel-local.md)
  TOOLS=(--allowedTools "Read" "Glob" "Grep" "Edit(memory/RESEARCH-LOG.md)" "Write(reports/**)" "Edit(reports/**)"
         --disallowedTools "Bash" "WebFetch" "WebSearch")
  SID=""; attempt=0
  while ! DONE; do
    attempt=$((attempt + 1))
    [ "$attempt" -gt "$MAX_ATTEMPTS" ] && { echo "gave up after $MAX_ATTEMPTS attempts"; exit 1; }
    echo "--- claude attempt $attempt (session ${SID:-new})"
    if [ -z "$SID" ]; then
      "$CLAUDE_BIN" -p "$PROMPT" --output-format json "${TOOLS[@]}" > "$WORK/claude.json" 2>"$WORK/claude.err"
    else
      "$CLAUDE_BIN" -p "Continue the task exactly where you left off and finish every remaining step (RESEARCH-LOG section + report file). Reply INTEL_DONE when both are written." \
        --resume "$SID" --output-format json "${TOOLS[@]}" > "$WORK/claude.json" 2>"$WORK/claude.err"
    fi
    NEWSID=$("$PY" -c "import json;print(json.load(open('$WORK/claude.json')).get('session_id',''))" 2>/dev/null)
    [ -n "$NEWSID" ] && SID="$NEWSID"
    DONE && break
    OUT="$(cat "$WORK/claude.json" "$WORK/claude.err" 2>/dev/null)"
    if echo "$OUT" | grep -qiE "usage limit|limit reached|rate.?limit|resets? (at|in)|overloaded|529|429"; then
      # "…limit reached|1766358000" (epoch) if present, else wait 30 min
      RESET=$(echo "$OUT" | grep -oE '\|[0-9]{10}' | head -1 | tr -d '|')
      NOW=$(date +%s)
      if [ -n "$RESET" ] && [ "$RESET" -gt "$NOW" ]; then WAIT=$((RESET - NOW + 120)); else WAIT=1800; fi
      echo "limit hit — sleeping ${WAIT}s then resuming"; sleep "$WAIT"
    else
      echo "claude ended without finishing:"; tail -c 600 "$WORK/claude.json"; tail -5 "$WORK/claude.err"; sleep 60
    fi
  done
fi

# ---------------------------------------------------------------- 3. persist
"$PY" scripts/intel_monitor.py --mode update-timestamps >/dev/null
git add memory/RESEARCH-LOG.md memory/intel-watchlist.md memory/transcript-queue.json memory/transcripts/ reports/
git -c user.name="regime-trader-bot" -c user.email="regime-trader-bot@users.noreply.github.com" \
  commit -q -m "youtube intel $DATE (local)" || { echo "nothing to commit"; exit 0; }
for i in 1 2 3 4; do
  git pull -q --rebase origin main && git push -q origin HEAD:main && { echo "pushed youtube intel $DATE"; exit 0; }
  sleep $((i * 15))
done
echo "push failed"; exit 1
