# Keep Laptop Running With Lid Closed

---

## Windows

1. Right-click Start → **Power Options**
2. Click **"Choose what closing the lid does"** (left sidebar)
3. Set **"When I close the lid"** → **"Do nothing"** (for both battery and plugged in)
4. Click **Save changes**

To also prevent sleep:
- Power Options → **Change plan settings** → **Change advanced power settings**
- Set **Sleep → Sleep after** → **Never** (plugged in)

---

## Ubuntu — Step 1: Disable Sleep on Lid Close

```bash
sudo nano /etc/systemd/logind.conf
```

Find and change these lines (remove the `#` to uncomment):
```
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
```

Save, then apply:
```bash
sudo systemctl restart systemd-logind
```

Test: close the lid — the machine should stay on (SSH still works, dashboard still accessible).

---

## Step 2: Keep Display Available for Chrome (Virtual Display)

When the lid is closed, there's no physical screen. Chrome automation needs a display to run.
Set up a virtual display that starts automatically:

```bash
# Install Xvfb (virtual framebuffer)
sudo apt install -y xvfb

# Create a systemd service for the virtual display
cat > ~/.config/systemd/user/xvfb.service << 'EOF'
[Unit]
Description=Virtual Display (Xvfb)
After=network.target

[Service]
ExecStart=/usr/bin/Xvfb :99 -screen 0 1920x1080x24
Restart=always

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user enable --now xvfb
```

Now Chrome can use `DISPLAY=:99` even with lid closed.

---

## Step 3: Prevent Battery Degradation

Keeping a laptop plugged in at 100% 24/7 degrades the battery over months.

**Dell laptops (check BIOS):**
- Reboot → press F2 for BIOS → look for "Battery Charge Configuration"
- Set to "Custom" → Max charge: 80%
- This keeps battery health better for long-term plugged-in use

**Ubuntu software option:**
```bash
# Check if your laptop supports charge threshold via TLP
sudo apt install -y tlp
sudo tlp start

# For supported laptops, set threshold in /etc/tlp.conf:
# START_CHARGE_THRESH_BAT0=40
# STOP_CHARGE_THRESH_BAT0=80
sudo systemctl enable --now tlp
```

---

## Step 4: Prevent System Suspend/Hibernate

Double-check that suspend is fully disabled:
```bash
sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
```

Verify:
```bash
systemctl status sleep.target
# Should show: masked
```

---

## Verification

After all steps, test with lid closed:

1. Close lid
2. From your Mac: `ssh YOUR_USERNAME@LAPTOP_TAILSCALE_IP "uptime"` → should respond
3. From your Mac: open `http://127.0.0.1:18789/` (with SSH tunnel) → dashboard loads
4. Chrome automation: `ssh ... "DISPLAY=:99 google-chrome --version"` → returns version

All four passing = lid-closed operation fully working.
