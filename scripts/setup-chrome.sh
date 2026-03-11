#!/usr/bin/env bash
# Set up Chrome for OpenClaw browser automation
# Creates a separate Chrome profile for OpenClaw (keeps your personal Chrome intact)
# Usage: bash setup-chrome.sh

set -e

CHROME_AUTOMATION_DIR="$HOME/.openclaw/chrome-automation"

echo "=== Chrome Automation Setup ==="
echo ""
echo "This creates a SEPARATE Chrome profile for OpenClaw."
echo "Your personal Chrome (bookmarks, accounts, history) is NOT touched."
echo ""

# ─── Check Chrome is installed ───────────────────────────────────────────────
which google-chrome &>/dev/null || { echo "ERROR: Chrome not installed. Run setup.sh first."; exit 1; }

# ─── Create OpenClaw Chrome profile directory ─────────────────────────────────
mkdir -p "$CHROME_AUTOMATION_DIR"
echo "Created profile dir: $CHROME_AUTOMATION_DIR"

# ─── Kill any existing Chrome on port 9222 ───────────────────────────────────
pkill -f "chrome.*9222" 2>/dev/null || true
sleep 1

# ─── Start virtual display if no monitor attached ────────────────────────────
if ! xdpyinfo -display :0 &>/dev/null 2>&1; then
  echo "No display detected — starting virtual display (Xvfb)..."
  Xvfb :99 -screen 0 1920x1080x24 &
  export DISPLAY=:99
  sleep 2
  echo "Virtual display started on :99"
else
  export DISPLAY=:0
  echo "Using physical display :0"
fi

# ─── Start Chrome with OpenClaw's separate profile ───────────────────────────
echo ""
echo "Starting Chrome with OpenClaw profile..."
echo "This Chrome window is ONLY for OpenClaw — your personal Chrome is separate."
echo ""

google-chrome \
  --user-data-dir="$CHROME_AUTOMATION_DIR" \
  --remote-debugging-port=9222 \
  --no-sandbox \
  --disable-dev-shm-usage \
  --window-size=1280,800 \
  "https://accounts.google.com" &

echo "Chrome started. You should see a new Chrome window."
echo ""
echo "In this Chrome window, log in to:"
echo "  - Reddit (reddit.com)"
echo "  - X/Twitter (x.com)"
echo "  - LinkedIn (linkedin.com)"
echo "  - Any other platforms you want OpenClaw to access"
echo ""
echo "These logins are stored in OpenClaw's own profile."
echo "Your personal Chrome profile (bookmarks, accounts) is completely separate."
echo ""
echo "Once logged in to all platforms, press ENTER to confirm sessions are saved..."
read -r

echo "Sessions saved to: $CHROME_AUTOMATION_DIR"
echo ""
echo "Chrome will now run in the background on port 9222 for OpenClaw to use."
echo "To restart Chrome automation: bash setup-chrome.sh"
