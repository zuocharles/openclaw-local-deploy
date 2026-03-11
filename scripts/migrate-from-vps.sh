#!/usr/bin/env bash
# Migrate OpenClaw from existing VPS to this machine
# Usage: bash migrate-from-vps.sh <VPS_IP> <SSH_KEY_PATH>
# Example: bash migrate-from-vps.sh 100.79.139.114 "/Users/charleszuo/Desktop/OpenClaw Key.pem"

set -e

VPS_IP="${1:?Usage: bash migrate-from-vps.sh <VPS_IP> <SSH_KEY_PATH>}"
SSH_KEY="${2:?Usage: bash migrate-from-vps.sh <VPS_IP> <SSH_KEY_PATH>}"
VPS_USER="${3:-ubuntu}"

echo "=== OpenClaw Migration: VPS → This Machine ==="
echo "Source: ${VPS_USER}@${VPS_IP}"
echo ""

# ─── Step 1: Verify source access ────────────────────────────────────────────
echo "[1/5] Verifying VPS access..."
ssh -i "$SSH_KEY" -o ConnectTimeout=10 "${VPS_USER}@${VPS_IP}" "openclaw --version" \
  || { echo "ERROR: Cannot connect to VPS. Check IP and SSH key."; exit 1; }
echo "VPS accessible."

# ─── Step 2: Show what will be migrated ──────────────────────────────────────
echo ""
echo "[2/5] Inventory on VPS:"
ssh -i "$SSH_KEY" "${VPS_USER}@${VPS_IP}" "du -sh ~/.openclaw/*/ 2>/dev/null | sort -h"

echo ""
read -p "Proceed with migration? (y/N) " CONFIRM
[[ "$CONFIRM" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 0; }

# ─── Step 3: Copy OpenClaw data ──────────────────────────────────────────────
echo ""
echo "[3/5] Copying ~/.openclaw from VPS..."
rsync -avz --progress \
  -e "ssh -i '${SSH_KEY}'" \
  "${VPS_USER}@${VPS_IP}:~/.openclaw/" \
  "$HOME/.openclaw/"
echo "Data copied."

# ─── Step 4: Verify key files ────────────────────────────────────────────────
echo ""
echo "[4/5] Verifying migration..."
MISSING=0
for f in "openclaw.json" "cron/jobs.json"; do
  if [ -f "$HOME/.openclaw/$f" ]; then
    echo "  ✓ $f"
  else
    echo "  ✗ MISSING: $f"
    MISSING=1
  fi
done

for agent_dir in "$HOME/.openclaw/workspace-"*/; do
  name=$(basename "$agent_dir")
  if [ -f "$agent_dir/SOUL.md" ]; then
    echo "  ✓ $name/SOUL.md"
  fi
done

[ "$MISSING" -eq 1 ] && echo "WARNING: Some files missing, check manually."

# ─── Step 5: Post-migration config fixes ─────────────────────────────────────
echo ""
echo "[5/5] Applying local config fixes..."

# Fix any VPS-specific paths in openclaw.json (workspaces reference /home/ubuntu)
if grep -q "/home/ubuntu" "$HOME/.openclaw/openclaw.json" 2>/dev/null; then
  sed -i "s|/home/ubuntu|$HOME|g" "$HOME/.openclaw/openclaw.json"
  echo "  ✓ Fixed VPS paths in openclaw.json"
fi

# Fix workspace paths in agent configs
for f in "$HOME/.openclaw/agents/"*/agent/*.json; do
  if grep -q "/home/ubuntu" "$f" 2>/dev/null; then
    sed -i "s|/home/ubuntu|$HOME|g" "$f"
    echo "  ✓ Fixed paths in $(basename $f)"
  fi
done

echo ""
echo "=== Migration Complete ==="
echo ""
echo "Next steps:"
echo "  1. Start gateway: systemctl --user start openclaw-gateway"
echo "  2. Verify: openclaw cron list"
echo "  3. Test: openclaw agent status personal-assistant"
echo "  4. Decommission VPS once confirmed working"
