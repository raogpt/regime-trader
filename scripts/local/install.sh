#!/usr/bin/env bash
# One-time setup on your own Mac/Linux machine. Paste in Terminal:
#   curl -fsSL https://raw.githubusercontent.com/raogpt/regime-trader/main/scripts/local/install.sh | bash
# (private repo? then:  gh api repos/raogpt/regime-trader/contents/scripts/local/install.sh -H "Accept: application/vnd.github.raw" | bash)
set -euo pipefail
REPO="${REGIME_TRADER_DIR:-$HOME/regime-trader-transcripts}"
URL="https://github.com/raogpt/regime-trader.git"

command -v git >/dev/null || { echo "git missing (macOS: run 'xcode-select --install')"; exit 1; }
PY="$(command -v python3 || true)"; [ -n "$PY" ] || { echo "python3 missing"; exit 1; }

if [ ! -d "$REPO/.git" ]; then
  echo "Cloning into $REPO (uses your existing GitHub login: gh / keychain / SSH)…"
  if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then gh repo clone raogpt/regime-trader "$REPO"
  else git clone "$URL" "$REPO"; fi
fi
cd "$REPO"
git fetch -q origin main && git checkout -q main && git reset -q --hard origin/main
"$PY" -m venv .venv-transcripts
.venv-transcripts/bin/pip install -q --upgrade pip "youtube-transcript-api>=1.2" requests "feedparser>=6.0"
chmod +x scripts/local/transcript_sync.sh scripts/local/youtube_intel.sh
CLAUDE_BIN="$(command -v claude || true)"
[ -n "$CLAUDE_BIN" ] || echo "WARNING: claude CLI not found — install Claude Code and run \`claude\` once to log in, then re-run this installer."

# Push-access check (dry run)
git push --dry-run -q origin HEAD:main || { echo "No push access — run 'gh auth login' and re-run."; exit 1; }

# Test BEFORE loading launchd jobs (RunAtLoad would start a sync in parallel and trip YouTube's rate limit)
echo "Transcript test on 5 YouTube sources (home IP, 10 s apart):"
REGIME_TRADER_DIR="$REPO" bash "$REPO/scripts/local/youtube_intel.sh" --test
echo
SYNC="$REPO/scripts/local/transcript_sync.sh"
if [ "$(uname)" = "Darwin" ]; then
  PLIST="$HOME/Library/LaunchAgents/com.regime-trader.transcripts.plist"
  mkdir -p "$HOME/Library/LaunchAgents"
  cat > "$PLIST" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.regime-trader.transcripts</string>
  <key>ProgramArguments</key><array><string>/bin/bash</string><string>$SYNC</string></array>
  <key>EnvironmentVariables</key><dict>
    <key>REGIME_TRADER_DIR</key><string>$REPO</string>
    <key>PATH</key><string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string>
  </dict>
  <key>StartCalendarInterval</key><array>
    <dict><key>Hour</key><integer>8</integer><key>Minute</key><integer>0</integer></dict>
    <dict><key>Hour</key><integer>20</integer><key>Minute</key><integer>0</integer></dict>
  </array>
  <key>RunAtLoad</key><true/>
</dict></plist>
PL
  launchctl unload "$PLIST" 2>/dev/null || true
  launchctl load "$PLIST"
  # Weekly YouTube intel — Saturday 23:00 local (Weekday 6). Runs at wake if the Mac was asleep.
  INTEL="$REPO/scripts/local/youtube_intel.sh"
  PLIST2="$HOME/Library/LaunchAgents/com.regime-trader.youtube-intel.plist"
  cat > "$PLIST2" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.regime-trader.youtube-intel</string>
  <key>ProgramArguments</key><array><string>/bin/bash</string><string>$INTEL</string></array>
  <key>EnvironmentVariables</key><dict>
    <key>REGIME_TRADER_DIR</key><string>$REPO</string>
    <key>CLAUDE_BIN</key><string>${CLAUDE_BIN:-$HOME/.local/bin/claude}</string>
    <key>PATH</key><string>$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string>
  </dict>
  <key>StartCalendarInterval</key><dict>
    <key>Weekday</key><integer>6</integer><key>Hour</key><integer>23</integer><key>Minute</key><integer>0</integer>
  </dict>
</dict></plist>
PL
  launchctl unload "$PLIST2" 2>/dev/null || true
  launchctl load "$PLIST2"
  echo "Installed weekly YouTube intel (Saturday 23:00). Log: ~/Library/Logs/regime-trader-youtube-intel.log"
  echo "Installed launchd job (08:00 + 20:00 local, catches up after sleep). Log: ~/Library/Logs/regime-trader-transcripts.log"
else
  INTEL="$REPO/scripts/local/youtube_intel.sh"
  ( crontab -l 2>/dev/null | grep -v -e transcript_sync.sh -e youtube_intel.sh
    echo "0 8,20 * * * REGIME_TRADER_DIR=$REPO /bin/bash $SYNC"
    echo "0 23 * * 6 REGIME_TRADER_DIR=$REPO CLAUDE_BIN=${CLAUDE_BIN:-claude} /bin/bash $INTEL" ) | crontab -
  echo "Installed weekly YouTube intel cron (Saturday 23:00). Log: ~/.regime-trader-youtube-intel.log"
  echo "Installed cron job (08:00 + 20:00). Log: ~/.regime-trader-transcripts.log"
  REGIME_TRADER_DIR="$REPO" bash "$SYNC" &
fi
echo "First sync started. Uninstall: launchctl unload ~/Library/LaunchAgents/com.regime-trader.transcripts.plist (macOS) or crontab -e (Linux)."
