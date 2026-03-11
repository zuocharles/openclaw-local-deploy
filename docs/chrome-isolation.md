# Chrome Isolation: Personal vs OpenClaw

---

## How It Works (No Separate User Needed)

Chrome supports multiple profiles via `--user-data-dir`. OpenClaw always launches Chrome
with its own separate directory, so your personal Chrome accounts are never touched.

| | Your Personal Chrome | OpenClaw's Chrome |
|--|--|--|
| Profile location | `~/.config/google-chrome/` | `~/.openclaw/chrome-automation/` |
| Accounts stored | Your Gmail, YouTube, etc. | Reddit, X, LinkedIn (for OpenClaw) |
| Who can access | Only you (when you open Chrome normally) | Only OpenClaw scripts |
| Visible to OpenClaw | No | Yes |

They share the same Chrome binary (`/usr/bin/google-chrome`) but are completely separate instances.

---

## Downside of Using the Same Linux User

Running OpenClaw as the same Linux user as yourself (vs a dedicated system user) means:

| Risk | Reality |
|------|---------|
| OpenClaw could read your files | True — but only if you give it a task that does this. It won't do it autonomously. |
| OpenClaw could access your Chrome profile | Only if you tell it the path. It uses `--user-data-dir` so it always stays in its own profile. |
| A compromised skill could read files | Theoretical risk — same as any software you install |
| Simpler to set up | True — no user switching, no sudo, VNC works directly |

**Verdict:** For a personal machine running your own agents, same-user is fine. The Chrome profile separation is the important isolation layer. File access is controlled by what tasks you give Locke.

---

## File Isolation (What OpenClaw Can and Can't Access)

If you want to explicitly block OpenClaw from certain folders, you can use file permissions:

```bash
# Make your personal Documents folder unreadable to scripts running as you
# (This is unusual — normally you trust your own agents)
chmod 700 ~/Documents
chmod 700 ~/Desktop/personal-stuff

# OpenClaw workspace — only its own files
chmod 700 ~/.openclaw/
```

More practically: just don't give Locke tasks that involve your personal files.
OpenClaw doesn't proactively explore your filesystem — it only reads/writes what it's told to.

---

## What Gets Shared (and Why It's Fine)

When running as the same user:
- **Network access**: OpenClaw can make web requests (expected, needed)
- **System commands**: Only if `exec` tool is enabled in config
- **Your dotfiles**: Readable but never touched unless explicitly tasked
- **Chrome personal profile**: Separate directory, never accessed by default

The practical isolation model: **Chrome profiles for browser separation, task scope for file separation.**
