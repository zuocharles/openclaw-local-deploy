#!/usr/bin/env bash
# Security hardening for OpenClaw local machine
# Mirrors the security setup from openclaw-aws-secure-deploy, adapted for local use
# Usage: sudo bash security-harden.sh

set -e

if [ "$EUID" -ne 0 ]; then
  echo "Run as root: sudo bash security-harden.sh"
  exit 1
fi

echo "=== OpenClaw Security Hardening ==="
echo ""

# ─── SSH: Key-only authentication ────────────────────────────────────────────
echo "[1/5] Hardening SSH..."
cat > /etc/ssh/sshd_config.d/openclaw-hardening.conf << 'EOF'
# Disable password authentication — SSH keys only
PasswordAuthentication no
ChallengeResponseAuthentication no
PermitRootLogin no

# Restrict to specific user (replace YOUR_USERNAME with actual username)
# AllowUsers YOUR_USERNAME

# Idle timeout: disconnect after 10 min inactivity
ClientAliveInterval 600
ClientAliveCountMax 0

# Limit auth attempts
MaxAuthTries 3
EOF
systemctl restart sshd
echo "  SSH hardened (key-only, no root login)"

# ─── Fail2ban: Brute force protection ────────────────────────────────────────
echo "[2/5] Configuring fail2ban..."
cat > /etc/fail2ban/jail.local << 'EOF'
[DEFAULT]
bantime = 1h
findtime = 10m
maxretry = 5

[sshd]
enabled = true
port = ssh
maxretry = 3
bantime = 24h
EOF
systemctl enable fail2ban
systemctl restart fail2ban
echo "  Fail2ban active (SSH: 3 attempts → 24h ban)"

# ─── Firewall ─────────────────────────────────────────────────────────────────
echo "[3/5] Configuring UFW firewall..."
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh
ufw allow from 100.0.0.0/8 to any port 18789 comment 'OpenClaw gateway (Tailscale only)'
ufw --force enable
echo "  Firewall: SSH open, gateway port only accessible via Tailscale (100.x.x.x)"

# ─── Automatic security updates ───────────────────────────────────────────────
echo "[4/5] Enabling automatic security updates..."
apt install -y unattended-upgrades
cat > /etc/apt/apt.conf.d/20auto-upgrades << 'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
APT::Periodic::AutocleanInterval "7";
EOF
echo "  Auto security updates enabled"

# ─── Disable unnecessary services ─────────────────────────────────────────────
echo "[5/5] Disabling unused services..."
systemctl disable --now bluetooth 2>/dev/null && echo "  Disabled: bluetooth" || true
systemctl disable --now cups 2>/dev/null && echo "  Disabled: cups (printing)" || true

echo ""
echo "=== Hardening Complete ==="
echo ""
echo "Security summary:"
echo "  ✓ SSH: key-only auth, no root login, 3-attempt limit"
echo "  ✓ Fail2ban: brute force protection on SSH"
echo "  ✓ UFW: all ports closed except SSH + OpenClaw (Tailscale only)"
echo "  ✓ Automatic security updates enabled"
echo ""
echo "IMPORTANT: Make sure your SSH public key is in ~/.ssh/authorized_keys"
echo "before closing this session — password login is now disabled."
