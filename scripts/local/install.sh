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
.venv-transcripts/bin/pip install -q --upgrade pip "youtube-transcript-api>=1.2" requests
chmod +x scripts/local/transcript_sync.sh

# Push-access check (dry run)
git push --dry-run -q origin HEAD:main || { echo "No push access — run 'gh auth login' and re-run."; exit 1; }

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
  echo "Installed launchd job (08:00 + 20:00 local, catches up after sleep). Log: ~/Library/Logs/regime-trader-transcripts.log"
else
  ( crontab -l 2>/dev/null | grep -v transcript_sync.sh; echo "0 8,20 * * * REGIME_TRADER_DIR=$REPO /bin/bash $SYNC" ) | crontab -
  echo "Installed cron job (08:00 + 20:00). Log: ~/.regime-trader-transcripts.log"
  REGIME_TRADER_DIR="$REPO" bash "$SYNC" &
fi
echo "First sync started. Uninstall: launchctl unload ~/Library/LaunchAgents/com.regime-trader.transcripts.plist (macOS) or crontab -e (Linux)."
