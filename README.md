# openclaw-local-deploy

Deploy OpenClaw on a personal machine (laptop or Mac Mini) instead of a cloud VPS.
Adapted from [openclaw-aws-secure-deploy](https://github.com/zuocharles/openclaw-aws-secure-deploy) for local/self-hosted use.

**Supports:** Windows (native), Ubuntu 22.04 LTS, macOS (Mac Mini)
**Official Docs:** https://docs.openclaw.ai/

---

## Why Run Locally?

| | AWS t3.large | Hetzner VPS | Local Laptop |
|--|--|--|--|
| Monthly cost | ~$60 | ~$13 | $0 |
| Setup effort | Medium | Medium | Medium |
| Visual monitoring | noVNC only | noVNC only | Native screen + VNC |
| Chrome automation | Headless only | Headless only | Can watch on screen |
| Uptime dependency | AWS | Hetzner | Your internet |

---

## Quick Start

### Option A: Windows (Keep Existing OS — Easiest)

OpenClaw has a native Windows installer. No Ubuntu required.

```powershell
# Run in PowerShell as Administrator
iwr -useb https://openclaw.ai/install.ps1 | iex

# Then run onboarding
openclaw onboard
```

For lid-closed operation on Windows, see docs/lid-closed-setup.md (Windows section).

### Option B: Ubuntu (Clean Install — Recommended for Best Compatibility)

```bash
# 1. Download Ubuntu 22.04 LTS: https://ubuntu.com/download/server
# 2. Flash to USB: https://etcher.balena.io/
# 3. Boot from USB (F12 on Dell), select "Install Ubuntu Server"

# 4. Clone this repo and run setup
git clone https://github.com/zuocharles/openclaw-local-deploy.git
cd openclaw-local-deploy
bash scripts/setup.sh

# 5. Harden security
sudo bash scripts/security-harden.sh

# 6. Start gateway
systemctl --user start openclaw-gateway

# 7. Run onboarding
openclaw onboard
```

### Migrating From an Existing VPS

```bash
bash scripts/migrate-from-vps.sh 100.79.139.114 "/path/to/key.pem"
```

### Set Up Chrome for Browser Automation

```bash
bash scripts/setup-chrome.sh
```

---

## Key Differences From VPS Setup

### Brave API Key — Goes in `tools.web.search.apiKey`

**NOT in auth-profiles.json.** This is the most common mistake.

```json
{
  "tools": {
    "web": {
      "search": {
        "enabled": true,
        "provider": "brave",
        "apiKey": "YOUR_BRAVE_API_KEY"
      }
    }
  }
}
```

`auth-profiles.json` is only for AI model tokens (Moonshot, Anthropic, etc.).

### Gateway Restart Required After Config Changes

```bash
systemctl --user restart openclaw-gateway
```

### Web Dashboard

```
http://127.0.0.1:18789/
```

Or from another device via SSH tunnel:
```bash
ssh -L 18789:localhost:18789 USER@LAPTOP_TAILSCALE_IP
```

---

## Visual Monitoring

See docs/visual-monitoring.md for all options:

- **Web dashboard** (port 18789) — session transcripts, cron status, memory
- **Physical screen** — Chrome automation visible when lid is open
- **VNC** — remote desktop from Mac via SSH tunnel
- **noVNC** — same but in browser, no app needed
- **Log tail** — `journalctl --user -u openclaw-gateway -f`

---

## File Structure

```
scripts/
  setup.sh                 # Full Ubuntu install + OpenClaw setup
  migrate-from-vps.sh      # Migrate from existing VPS
  setup-chrome.sh          # Chrome automation profile setup
  security-harden.sh       # SSH, firewall, fail2ban hardening

config/
  openclaw.json.template   # OpenClaw config with correct structure
  openclaw-gateway.service # systemd user service

docs/
  lid-closed-setup.md      # Keep laptop running with lid closed
  visual-monitoring.md     # All ways to watch agents work
  chrome-isolation.md      # Personal Chrome vs OpenClaw Chrome
```

---

## Security Model

- **SSH**: Key-only authentication, no root login, 3-attempt limit
- **Firewall**: All ports closed except SSH + OpenClaw gateway (Tailscale-only)
- **Fail2ban**: Auto-ban IPs after failed SSH attempts
- **Chrome**: Separate profile for OpenClaw, personal accounts untouched
- **File access**: OpenClaw runs as your user but only acts on what it's tasked to do
- **Tailscale**: Secure mesh network for remote access without exposing ports

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `web_search` says missing Brave API key | Key must be in `tools.web.search.apiKey` in openclaw.json, not auth-profiles.json |
| Gateway doesn't restart | `systemctl --user restart openclaw-gateway` |
| Chrome won't start (no display) | `sudo systemctl --user enable --now xvfb` |
| Can't SSH with lid closed | See docs/lid-closed-setup.md — need to disable lid suspend |
| Reddit blocked on web_fetch | Use `web_search` with `site:reddit.com` query instead |
| Sessions expired after 30 days | Re-run `bash scripts/setup-chrome.sh` to log in again |
