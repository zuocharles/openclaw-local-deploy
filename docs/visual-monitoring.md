# Watching OpenClaw Work Visually

One of the advantages of running on a local laptop vs a VPS is you can see exactly what agents are doing.

---

## Option 1: Web Dashboard (Easiest — Works From Any Browser)

The OpenClaw web UI shows active sessions, agent activity, memory, and cron jobs in real-time.

**Access from the laptop itself:**
```
http://127.0.0.1:18789/
```

**Access from your Mac (while on same network or Tailscale):**
```bash
# Forward the port via SSH
ssh -L 18789:localhost:18789 YOUR_USERNAME@LAPTOP_TAILSCALE_IP

# Then open in browser:
http://127.0.0.1:18789/
```

This shows you session transcripts live — you can see every message the agent sends and receives.

---

## Option 2: Watch Chrome Work on Screen (Laptop Lid Open)

If the laptop lid is open and connected to a monitor, Chrome automation runs visibly.

Just launch Chrome for OpenClaw on the physical display:
```bash
DISPLAY=:0 google-chrome \
  --user-data-dir="$HOME/.openclaw/chrome-automation" \
  --remote-debugging-port=9222 \
  --no-sandbox &
```

You'll see Chrome open and navigate in real-time as Locke controls it.

---

## Option 3: VNC — Remote Desktop From Your Mac

This lets you see the full Ubuntu desktop from your Mac, even with lid closed.

**On the laptop (one-time setup):**
```bash
# Install TigerVNC server
sudo apt install -y tigervnc-standalone-server

# Set VNC password
vncpasswd

# Start VNC server on display :1
vncserver :1 -geometry 1280x800 -depth 24
```

**On your Mac (connect via SSH tunnel):**
```bash
# Forward VNC port securely
ssh -L 5901:localhost:5901 YOUR_USERNAME@LAPTOP_TAILSCALE_IP

# Then open in VNC Viewer (download free from realvnc.com):
# Connect to: localhost:5901
```

Start Chrome on the VNC display:
```bash
DISPLAY=:1 google-chrome \
  --user-data-dir="$HOME/.openclaw/chrome-automation" \
  --remote-debugging-port=9222 &
```

---

## Option 4: Live Log Tail

Watch exactly what OpenClaw is doing in the terminal:
```bash
# All gateway activity
journalctl --user -u openclaw-gateway -f

# Agent session output (replace personal-assistant with agent name)
openclaw agent logs personal-assistant --follow
```

---

## Option 5: noVNC (Browser-Based Remote Desktop — No App Needed)

Same as VNC but accessible from any browser on your Mac — no VNC client needed.

```bash
# Install noVNC
sudo apt install -y novnc

# Start (in background)
websockify --daemon --web /usr/share/novnc 6080 localhost:5901

# Access from Mac browser (via SSH tunnel on port 6080):
ssh -L 6080:localhost:6080 YOUR_USERNAME@LAPTOP_TAILSCALE_IP
# Then open: http://localhost:6080/vnc.html
```

---

## Recommended Setup

| Goal | Method |
|------|--------|
| Quick status check | Web dashboard (18789) |
| Watch Chrome browse | VNC or lid-open display |
| Debug agent logic | Live log tail |
| Full desktop view | noVNC in browser |

For most purposes, the **web dashboard** at port 18789 is enough — it shows the full conversation transcript including tool calls.
