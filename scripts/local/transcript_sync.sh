#!/usr/bin/env bash
# transcript_sync.sh — run on YOUR computer (home IP is not blocked by YouTube).
# Pulls main, drains memory/transcript-queue.json, pushes transcripts back.
# Installed by scripts/local/install.sh; scheduled daily via launchd (macOS) / cron (Linux).
set -uo pipefail
REPO="${REGIME_TRADER_DIR:-$HOME/regime-trader-transcripts}"
cd "$REPO" || exit 1
VENV="$REPO/.venv-transcripts"
LOG="$HOME/Library/Logs/regime-trader-transcripts.log"
[ -d "$HOME/Library/Logs" ] || LOG="$HOME/.regime-trader-transcripts.log"
exec >>"$LOG" 2>&1
echo "=== $(date -u +%FT%TZ) transcript sync ==="

git fetch -q origin main && git checkout -q main && git reset -q --hard origin/main || { echo "git pull failed"; exit 1; }
"$VENV/bin/python" scripts/fetch_transcripts.py --delay 10
git add memory/transcripts/ memory/transcript-queue.json
if git diff --staged --quiet; then echo "no changes"; exit 0; fi
git -c user.name="regime-trader-bot" -c user.email="regime-trader-bot@users.noreply.github.com" \
  commit -q -m "transcripts fetched $(date -u +%Y-%m-%d) (local)"
for i in 1 2 3; do
  git pull -q --rebase -X theirs origin main && git push -q origin HEAD:main && { echo "pushed"; exit 0; }
  sleep $((i * 10))
done
echo "push failed"; exit 1
