#!/usr/bin/env bash
# OpenClaw Local Machine Setup Script
# For Ubuntu 22.04 LTS on a dedicated laptop (Dell XPS 13, etc.)
# Usage: bash setup.sh

set -e

echo "=== OpenClaw Local Setup ==="
echo "This script installs OpenClaw on a fresh Ubuntu machine."
echo ""

# ─── 1. System Updates ───────────────────────────────────────────────────────
echo "[1/8] Updating system packages..."
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl wget git ufw fail2ban xvfb x11vnc net-tools

# ─── 2. Node.js ──────────────────────────────────────────────────────────────
echo "[2/8] Installing Node.js 20..."
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo bash -
sudo apt install -y nodejs
echo "Node version: $(node --version)"

# ─── 3. OpenClaw ─────────────────────────────────────────────────────────────
echo "[3/8] Installing OpenClaw..."
sudo npm install -g @openclaw/cli
echo "OpenClaw version: $(openclaw --version)"

# ─── 4. Chrome (for browser automation) ──────────────────────────────────────
echo "[4/8] Installing Google Chrome..."
wget -q -O /tmp/google-chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
sudo apt install -y /tmp/google-chrome.deb
rm /tmp/google-chrome.deb
echo "Chrome installed: $(google-chrome --version)"

# ─── 5. Playwright (for social media automation) ─────────────────────────────
echo "[5/8] Installing Playwright..."
python3 -m venv ~/playwright-env
source ~/playwright-env/bin/activate
pip install playwright
playwright install chromium
deactivate
echo "Playwright ready."

# ─── 6. Tailscale (secure remote access) ─────────────────────────────────────
echo "[6/8] Installing Tailscale..."
curl -fsSL https://tailscale.com/install.sh | sh
echo "Tailscale installed. Run 'tailscale up' after setup to join your network."

# ─── 7. Firewall ─────────────────────────────────────────────────────────────
echo "[7/8] Configuring firewall..."
sudo ufw --force reset
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw allow 18789/tcp comment 'OpenClaw gateway (local only)'
sudo ufw --force enable
echo "Firewall configured."

# ─── 8. Systemd Service ───────────────────────────────────────────────────────
echo "[8/8] Installing OpenClaw gateway service..."
OPENCLAW_BIN=$(which openclaw)
mkdir -p ~/.config/systemd/user

cat > ~/.config/systemd/user/openclaw-gateway.service << EOF
[Unit]
Description=OpenClaw Gateway
After=network.target

[Service]
Type=simple
ExecStart=${OPENCLAW_BIN} gateway start
Restart=always
RestartSec=10
Environment=HOME=$HOME
Environment=PATH=$PATH
Environment=DISPLAY=:99

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user enable openclaw-gateway
echo "Gateway service installed."

echo ""
echo "=== Setup Complete ==="
echo ""
echo "Next steps:"
echo "  1. Run 'tailscale up' to join your Tailscale network"
echo "  2. Run 'openclaw onboard' to configure your agents"
echo "  3. Run 'bash migrate-from-vps.sh' if migrating from a VPS"
echo "  4. Start gateway: systemctl --user start openclaw-gateway"
echo "  5. Dashboard: http://127.0.0.1:18789/"
echo ""
echo "To watch Chrome work visually: bash ../docs/visual-monitoring.md"
