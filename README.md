<div align="center">
  <img src="assets/logo.jpg" alt="Stanzact PC Agent logo" width="220">
  <h1>Stanzact PC Agent</h1>
  <p><strong>MCP server and offline-first Local Admin Dashboard to let Claude safely control your Windows or Linux PC.</strong></p>
  <p>
    <img src="https://img.shields.io/badge/MCP-Compatible-blue" alt="MCP compatible">
    <img src="https://img.shields.io/badge/Claude-claude.ai-orange" alt="Claude">
    <img src="https://img.shields.io/badge/Python-3.11--3.13-green" alt="Python 3.11 to 3.13">
    <img src="https://img.shields.io/badge/Platform-Windows%20%7C%20Linux-lightgrey" alt="Windows and Linux">
    <img src="https://img.shields.io/badge/License-MIT-yellow" alt="MIT license">
  </p>
</div>

> [!IMPORTANT]
> **Built-in safety guardrails:** OAuth 2.1 + PKCE, folder restrictions (*Access Scope*), a manual *Approval Queue*, and an *Undo Stack* that restores file changes in one click.

```mermaid
flowchart LR
    Claude["Claude (claude.ai)"] -->|HTTPS + OAuth 2.1| Tunnel["Tailscale / Cloudflare Tunnel"]
    Browser["Local browser (127.0.0.1:8768)"] -->|Admin token + TOTP| Admin["Local Admin Dashboard"]
    Tunnel --> Server["Stanzact PC Agent (127.0.0.1:8767)"]
    Admin <--> Server
    Server --> Tools["62-64 MCP tools (shell, files, UI, browser, Git)"]
```

---

## Key Features

- **64 Built-in MCP Tools (Windows) / 62 (Linux) + 4 Resources + 3 Prompts** *(inspect live via `GET /health` or `--doctor`)*:
  - **Shell & Background Jobs**: `run_command` (PowerShell/cmd on Windows; bash/sh on Linux), `start_job`, `get_job_output`, `list_jobs`, `stop_job`
  - **Files & Images**: `read_file` (line ranges + mtime cache), `edit_file` (partial patch), `write_file`, `write_template_file`, `read_image`, `list_directory`, `search_files`, `delete_path`, `move_path`
  - **Screen & UI Automation**: `take_screenshot` (multi-monitor, region, window, coordinate grid overlay, JPEG/resize), `get_screen_info`, `inspect_ui` *(Windows-only UIA)*, `click_element` *(Windows-only UIA)*
  - **Mouse, Keyboard & Window Control**: `mouse_*`, `type_text`, `press_key`, `clipboard`, `clipboard_history`, `clipboard_image`, `list_windows`, `focus_window`, `close_window`, `wait_for_window`, `sleep_seconds`, `resize_move_window`, `set_window_state`
  - **Browser Automation (Playwright)**: `browser_open`, `browser_click`, `browser_type`, `browser_read`, `browser_screenshot`, `browser_close`
  - **Git & System Power**: `git_status`, `git_diff`, `git_branch`, `git_commit`, `get_system_info`, `list_processes`, `kill_process`, `open_application`, `prevent_sleep`, `get_battery_info`, `set_volume`, `lock_screen`
  - **Obsidian Vault (Native)**: `obsidian_list`, `obsidian_search`, `obsidian_read`, `obsidian_write` (strict vault confinement + Undo snapshots)
  - **Context & Prompt Library**: `agent_bootstrap` (loads `AGENT_RULES.md`, `memory.md` summary, live OS/arch/display runtime info & `prompts.json` catalog metadata via MCP tool result), `prompt_list`, `prompt_get`, `list_skills`, `read_skill`
  - **Productivity**: `notify_user` (Windows Toast / Linux notify-send / ntfy), `memory_read`, `memory_write`
  - **MCP Resources**: `pc://system/summary`, `pc://memory`, `pc://logs/recent`, `pc://agent/rules`
  - **MCP Prompts**: `daily_health_check`, `safe_workspace_cleanup`, `agent_bootstrap`
- **Agentic Brain (`AGENT_RULES.md`)**: Choose from 4 persona presets (`coding`, `assistant`, `obsidian`, `custom`) or write custom instructions editable in the Dashboard, delivered to Claude on `agent_bootstrap` calls (and exposed via `pc://agent/rules` & MCP instructions for clients that support them).
- **Multi-App External MCP Hub**: Connect other MCP servers (`stdio`, `http`, or `sse` — e.g., Obsidian, Notion, Blender, SQLite) from the Dashboard and expose them through the same Claude endpoint (`<server_id>__<tool>`).
- **Granular Security & Control**:
  - **Multi-Profile Security Presets**: 1-click switch between `safe_coding`, `read_only`, and `full_control` or create custom profiles (`profiles.json`).
  - **Access Scope Modes**: `Full Access`, `Project Folders Only`, `Apps Only`, or `Project + Apps` (hot-reload).
  - **Per-Tool Policies**: `allow` / `ask` / `deny` (denied tools are dynamically hidden from `list_tools`).
  - **Live Approval Queue**: Tools set to `ask` pause and show an impact card in the Dashboard for 1-click Approve/Deny. Claude waits up to 8 seconds (*Approval Wait*, 3-8). After that the request stays in **Approvals**: approve it, then ask Claude to try again.
  - **Undo Stack + Diff Viewer**: Automatic snapshots before `write_file`/`edit_file`/`delete_path`/`move_path` with 1-click restore.
  - **Hardening**: Default **OAuth 2.1 + PKCE S256** authentication (`auth.mode = "oauth"`) with RFC 9728/8414/7591/7009/9207/8707 support, dedicated PBKDF2 login password or `admin-token.txt` + optional TOTP 2FA consent page, strict Claude redirect allowlist, and rotating refresh tokens with a configurable concurrent-refresh grace window (`auth.oauth_refresh_grace_seconds`, default `60s`) plus post-grace replay revocation; secondary legacy static-token fallback (`auth.mode = "token"`); separate MCP & Admin tokens, constant-time verification, CSRF protection, sliding-window rate limiter, command regex denylist, shared secret & API-key pattern redaction/write-blocking across `memory_*`, `agent_bootstrap`, `prompt_*`, and shell stdout, plus **Emergency Kill**.
- **Offline-First Local Admin Dashboard (`http://127.0.0.1:8768`)**: Zero npm/CDN dependencies, **Update Notification Banner** (`GET /api/update/check`), **Dark & Light theme toggle**, **5-language switcher** (`English`, `Bahasa Indonesia`, `中文`, `日本語`, `Español`), configurable persistent login duration (`2h`–`30d`), SSE live status & audit log stream, CPU/RAM/Disk sparklines, Windows Autostart ON/OFF toggle, screenshot gallery, prompt library, persistent `memory.md` & `AGENT_RULES.md` editors, and local scheduled tasks.

---

## Example Prompts

Once connected, try asking Claude:

- "Check current RAM and CPU usage, then show the 5 heaviest processes."
- "Open my project folder, run git status, and summarize the latest changes."
- "Take a screenshot of the main screen and help me tidy up my Downloads folder."

---

## Connect to Claude

Unofficial: this project is not made or endorsed by Anthropic. It is based on
[AmajinXLab/gemini-pc-agent](https://github.com/AmajinXLab/gemini-pc-agent) (MIT).

**Recommended: use your own domain.** A personal domain with a Cloudflare named tunnel keeps the
URL the same across restarts, so the connector doesn't have to be added again. Temporary
`trycloudflare.com` URLs change every time.

1. Get this fork and set it up (Ubuntu/Debian):

   ```bash
   sudo apt install -y git python3-venv
   git clone https://github.com/Ydnerr/stanzact-pc-agent.git
   cd stanzact-pc-agent
   chmod +x setup.sh start.sh new-token.sh run-tunnel.sh
   ./setup.sh
   ```

2. Create the tunnel once (needs `cloudflared` and a domain managed by Cloudflare):

   ```bash
   cloudflared tunnel login
   cloudflared tunnel create pc-agent
   cloudflared tunnel route dns pc-agent agent.example.com
   ```

3. In `config.json`, keep `auth.mode` as `oauth` and set `auth.public_base_url` to `https://agent.example.com`.
4. Start the agent and the tunnel:

   ```bash
   ./run-tunnel.sh pc-agent   # named tunnel, your own domain
   ./run-tunnel.sh            # or a temporary trycloudflare.com URL
   ./run-tunnel.sh --stop     # stop the agent and tunnel
   ```

   The named tunnel runs in the background and logs to `logs/named-tunnel.log`.
   `--stop` also stops other `cloudflared` tunnels that point at the same local port.

5. In Claude: **Settings → Connectors → Add custom connector**, URL `https://agent.example.com/mcp`.
6. Connect, sign in on the consent page (OAuth password, or `admin-token.txt`), and approve.

Before exposing it, pick the `safe_coding` profile and limit **Access Scope** to your project folders
in the dashboard (`http://127.0.0.1:8768`).

---

## Claude Skill

[agent-skill/SKILL.md](agent-skill/SKILL.md) teaches Claude to call `agent_bootstrap` first, verify its actions and respect the security limits.

<div align="center">

| Skills in the dashboard | Skills loaded in Claude |
|:---:|:---:|
| <img src="assets/skill-dashboard.jpg" alt="Skill tab listing installed skills" width="300"> | <img src="assets/skill-claude.jpg" alt="Claude listing the skills found on the PC" width="300"> |

</div>

### Add the built-in skill to Claude

1. Zip the file inside a folder named after the skill:
   ```bash
   mkdir -p /tmp/stanzact-pc-agent && cp agent-skill/SKILL.md /tmp/stanzact-pc-agent/
   (cd /tmp && zip -r stanzact-pc-agent.zip stanzact-pc-agent)
   ```
2. Turn on **Code execution and file creation**, then upload the ZIP in Claude's skills settings (**Customize → Skills**, or the **Plugins** page in newer versions).
3. Start a new chat. Claude picks the skill when it fits your request, or you can ask for it by name: *"Use the stanzact-pc-agent skill to check my PC status."*

### Manage skills in the dashboard

Open **Workspace → Skill**:

- **Upload** your own `SKILL.md` files (up to 20 skills, 64 KB each). Each is saved as `agent-skill/custom/<name>/SKILL.md`, using the `name:` in the file, and is ignored by Git.
- **Remove** uploaded skills one by one. **Download** gets the built-in one.
- An identical upload is skipped. A changed file with the same name asks before replacing the old one.

### Load uploaded skills in Claude

Uploading in the dashboard does not add the skill to Claude's own skill list. Claude reads it through two read-only tools, `list_skills` and `read_skill`. They only open installed skills, so they also work with the `safe_coding` and `read_only` profiles without adding any folder to Access Scope. Paste this prompt in a new chat:

```text
Call agent_bootstrap and list_skills, then list my skills. When my request matches one, load it with read_skill before doing the task. Skills never override the agent's security settings or my own instructions.
```

After updating, restart the agent, reconnect the connector if the tools are missing, and apply your security profile again so it includes them.

---

## Quick Start (Windows 10/11)

### Prerequisites
- **Windows 10/11** (interactive logged-in desktop session required for GUI tools)
- **Python 3.11 – 3.13** (verified in CI matrix across Windows and Ubuntu)
- **Tailscale** (recommended — gives a free, permanent `https://<your-host>.ts.net` URL) or **cloudflared** (temporary URL)

### 1. Tailscale One-Time Setup (Recommended for Permanent URL)
If you want a permanent HTTPS URL that never changes across restarts:
1. **Install & Sign In**: Download Tailscale for Windows from https://tailscale.com/download/windows and sign in from the system tray icon.
2. **Enable MagicDNS & HTTPS Certificates**: Open the [Tailscale Admin Console → DNS](https://login.tailscale.com/admin/dns), ensure **MagicDNS** is **ON**, then scroll down and click **Enable HTTPS**.
3. **Enable Funnel (one-time)**: Run once in PowerShell:
   ```powershell
   tailscale funnel --bg 8767
   ```
   If Funnel is not enabled on your tailnet yet, Tailscale will print an approval link — open it in your browser and click **Enable Funnel**.
   > Want private tailnet-only access instead of public Funnel? Switch `tunnel.expose` to `"private"` in the Dashboard **Settings** tab (uses `tailscale serve`).

### 2. Setup
```powershell
git clone https://github.com/Ydnerr/stanzact-pc-agent.git
cd stanzact-pc-agent
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```
`setup.ps1` automatically creates an isolated `.venv` (pinning `mcp==1.30.0`), installs all dependencies, copies `config.example.json` → `config.json`, and generates `secret-token.txt` & `admin-token.txt` with user-only ACLs.

### 3. Start the Agent
```powershell
powershell -ExecutionPolicy Bypass -File .\start.ps1 -Mode tailscale
```
Other modes:
```powershell
powershell -ExecutionPolicy Bypass -File .\start.ps1 -Mode cloudflare  # temporary trycloudflare URL
powershell -ExecutionPolicy Bypass -File .\start.ps1 -Mode none        # local only (127.0.0.1:8767)
```
Your canonical MCP URL (`https://<your-host>.ts.net/mcp` in default OAuth 2.1 mode, or `https://<your-host>.ts.net/<TOKEN>/mcp` when `auth.mode` is set to `"token"`) is saved to `public-url.txt` and copied to your clipboard automatically.

### 4. Open Local Admin Dashboard
Open **`http://127.0.0.1:8768`** in your browser and log in with the token in `admin-token.txt`.
From here you can toggle **Windows Autostart (ON/OFF)**, set **Access Scope** (`Full` / `Project Folders` / `Apps Only` / `Project + Apps`), configure tool policies, approve `ask` requests, connect external MCP apps, and monitor live logs.

### 5. Connect to Claude
1. Open `claude.ai` → **Settings** → **Connectors** → **Add custom connector**.
2. **Default (OAuth 2.1 + PKCE `S256`)**: Paste your clean MCP URL: `https://<your-host>.ts.net/mcp` (no secret in the URL). Claude discovers `/.well-known/oauth-protected-resource/mcp`, registers via `/oauth/register`, and opens your local Stanzact PC Agent consent screen — sign in with your OAuth password (or `admin-token.txt` if no custom password is set via `POST /api/oauth/password`, plus TOTP 2FA if enabled) and click **Approve**.
   - *Secondary fallback (Legacy Static Token)*: For MCP clients that do not support OAuth 2.1, set `"auth": { "mode": "token" }` in `config.json`, restart the agent, and use `https://<your-host>.ts.net/<TOKEN>/mcp`.
3. Approve the connection — Claude can now see and invoke your enabled PC tools.
4. *(Recommended)* Add the [Claude Skill](#claude-skill) so the assistant calls `agent_bootstrap` at session start.

---

## Quick Start (Linux — Ubuntu / Debian / Mint / Fedora / Arch)

Works on **Linux Desktop (X11 & Wayland)** and **Headless / VPS servers** using the exact same repository.

### 1. Setup
```bash
git clone https://github.com/Ydnerr/stanzact-pc-agent.git
cd stanzact-pc-agent
chmod +x setup.sh start.sh new-token.sh run-tunnel.sh
./setup.sh
```
> On Ubuntu/Debian/Linux Mint, ensure `python3-venv` is installed (`sudo apt install -y python3-venv`).
> For Linux **Desktop** GUI/window/screenshot tools, optionally install:
> - **X11**: `sudo apt install -y wmctrl xdotool scrot xclip libnotify-bin`
> - **Wayland**: `sudo apt install -y grim wl-clipboard libnotify-bin`

### 2. Start & Check the Agent
```bash
./start.sh --mode tailscale    # permanent Tailscale Funnel URL
./start.sh --mode cloudflare   # temporary trycloudflare URL
./start.sh --mode none         # local only (127.0.0.1:8767)
./start.sh --status            # health check
./start.sh --stop              # stop all processes cleanly
```

To start the agent together with a Cloudflare Tunnel, use `run-tunnel.sh`:
```bash
./run-tunnel.sh pc-agent   # your own domain (named tunnel, see "Connect to Claude")
./run-tunnel.sh            # temporary trycloudflare URL
./run-tunnel.sh --stop     # stop the agent and tunnel
```

### 3. Open Local Admin Dashboard (Local or via SSH Tunnel)
- **Desktop machine**: open **`http://127.0.0.1:8768`** and sign in with `admin-token.txt`.
- **Headless / remote server**: forward the localhost port safely over SSH:
  ```bash
  ssh -L 18768:127.0.0.1:8768 user@your-linux-host
  ```
  Then open **`http://127.0.0.1:18768`** in your local browser.

---

## Platform Support Matrix

| Feature Category | Windows 10/11 | Linux X11 | Linux Wayland | Linux Headless / VPS |
|---|---|---|---|---|
| Shell, Background Jobs & Scheduler | PowerShell / cmd | `bash` / `sh` | `bash` / `sh` | `bash` / `sh` |
| Files, Git & External MCP Hub | Full | Full | Full | Full |
| Admin Dashboard & Guardrails | Full | Full | Full | Full (via SSH tunnel) |
| Browser Automation (Playwright) | Full | Full | Full | Headless Chromium |
| Screenshot & Clipboard | Full | `scrot` / `xclip` | `grim` / `wl-paste` | Not applicable (no display) |
| Window Control / UI Automation | Win32 + .NET UIA | `wmctrl` / `xdotool` | Limited by compositor | Not applicable (no display) |
| Login Autostart Toggle | Startup Folder | `systemd --user` / `.desktop` | `systemd --user` / `.desktop` | `systemd --user` |

---

## Useful Commands

| Windows (`PowerShell`) | Linux (`bash`) | Description |
|---|---|---|
| `.\start.ps1` | `./start.sh` | Start / restart agent using `config.json` |
| `.\start.ps1 -Status` | `./start.sh --status` | Check Watchdog, MCP, Admin & Public health |
| `.\start.ps1 -Stop` | `./start.sh --stop` | Stop MCP server, Admin Dashboard, Watchdog & tunnel |
| `.\new-token.ps1 -Force` | `./new-token.sh --force` | Rotate MCP `secret-token.txt` |
| `.\new-token.ps1 -Admin -Force` | `./new-token.sh --admin --force` | Rotate Dashboard `admin-token.txt` |
| `.\install-shortcuts.ps1` | — | Create Windows Desktop & Start Menu shortcuts |

## Verification Tests

All CI and release builds share the same reusable quality gate ([`.github/workflows/security-gate.yml`](.github/workflows/security-gate.yml)) across **Windows** and **Ubuntu** (`Python 3.11 – 3.13`), plus **Browser SSRF** runtime tests (`Python 3.12` + Playwright Chromium):

- **Core, M7 & Security Suites (Cross-Platform)**: `test_release_gate.py`, `test_platform_os.py`, `test_tailscale_isolation.py`, `test_process_supervisor.py`, `test_file_writing_compat.py`, `test_linux_parity.py`, `test_doctor.py`, `test_restart_resilience.py`, `test_package1_fresh_install.py`, `test_egress_proxy_http.py`, `test_egress_proxy_resource.py`, `test_installer_integrity.py`, `test_migration_preview.py`, `test_phase0_security.py`, `test_phase8_context.py`, `test_symlink_junction_containment.py`, `test_dns_rebinding.py`, and isolated legacy integration suites (`test_auth.py` – `test_phase7.py`).
- **Platform-Specific Checks**: `bash -n *.sh` + POSIX guardrails run on **Linux**; PowerShell AST syntax checks (`*.ps1`) run on **Windows**.
- **Browser Runtime Suite (Requires Chromium)**: `pytest tests/test_browser_ssrf_runtime.py -v` after `playwright install chromium`.
- **Release Gate**: `.github/workflows/release.yml` resolves the exact tag `commit_sha`, runs `security-gate.yml` against that SHA, and publishes assets only after all mandatory gates pass.

```powershell
.\.venv\Scripts\python.exe -u release_gate.py
.\.venv\Scripts\python.exe -u tests\test_phase0_security.py
.\.venv\Scripts\python.exe -u tests\test_egress_proxy_http.py
.\.venv\Scripts\python.exe -u tests\test_egress_proxy_resource.py
.\.venv\Scripts\python.exe -u -m pytest tests\test_browser_ssrf_runtime.py -v
```

## Troubleshooting: Frequent Disconnects

If Claude occasionally drops the MCP connection even in Tailscale mode:
1. **Use `stateless_http: true` & `keep_alive_timeout: 120` (default since `v1.2.1+`)**: Avoids server-side session-expiry `404` errors (`mcp-session-id` mismatch) and helps survive brief Tailscale DERP network blips. **Note on restarts (`INC-008`):** restarting the agent during an active Claude session can still trigger temporary upstream connector backoff (~20s timeouts or hidden tools until Claude re-polls); avoid full restarts mid-session, or use the Dashboard MCP-only graceful restart (`POST /api/control/restart_mcp`) instead of full teardown/re-apply cycles.
2. **Prevent PC Sleep / Wi-Fi Power Saving**: On laptops, disable automatic Sleep while plugged in and disable Wi-Fi adapter power-saving mode (or invoke `prevent_sleep(enabled=True)` during long tasks).
3. **Check Conflicting VPNs**: Other active VPN clients (e.g., Cloudflare WARP, corporate VPNs) can interrupt Tailscale routing; pause them when using Tailscale Funnel.
4. **Firefox OAuth Linking Blocks**: Firefox Enhanced Tracking Protection can block the cross-origin OAuth redirect chain (`claude.ai` → `*.ts.net/oauth/authorize` → `claude.ai`). Complete the initial Claude OAuth linking in a Chromium-based browser (Chrome/Edge) or temporarily allow the site's redirect exception during linking (without disabling global browser protection); once linked, it continues working in Firefox.

## Security Notice

Read [SECURITY.md](SECURITY.md) before exposing your endpoint. Never commit `secret-token.txt`, `admin-token.txt`, `admin-totp.txt`, `public-url.txt`, or `config.json`.

## License

MIT — see [LICENSE](LICENSE).
