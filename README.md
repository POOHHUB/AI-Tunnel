# Tunnel V4.1-New

> **A lightweight local control center for managing an AI Tunnel workspace.**
>
> **Credit:** POOHHUB & Zipher

[![Version](https://img.shields.io/badge/version-4.1--new-blue)](#)
[![Platform](https://img.shields.io/badge/platform-Windows-0078D6)](#)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE)](#)

## Overview

Tunnel V4.1-New is a Windows-based control center designed to make an AI Tunnel easier to run, configure, monitor, and manage from a simple terminal UI.

The project is designed around a few principles:

- **Simple:** common tunnel operations are available from one interface.
- **Lightweight:** designed to work comfortably on lower-end computers.
- **Modular:** tunnel, configuration, logging, projects, providers, and management functions are separated into scripts.
- **Permission-aware:** potentially sensitive operations can require approval.
- **Self-hosted configuration:** each user keeps their own tunnel ID, API key, workspace, and local settings.

## How it works

At a high level, the system works like this:

```text
+-----------------------+
|      User / TUI       |
|    scripts/tui.ps1    |
+-----------+-----------+
            |
            v
+-----------------------+
|   Local Control       |
|  manager / settings   |
|  project / provider   |
+-----------+-----------+
            |
            v
+-----------------------+
|     Tunnel Client     |
|    tunnel/gptwork     |
|        .yaml          |
+-----------+-----------+
            |
            v
+-----------------------+
|    Control Plane /    |
|     AI Tunnel API     |
+-----------------------+
```

The local scripts manage the user's workspace and tunnel client. The tunnel configuration contains the user's own tunnel identifier and references the API key through an environment variable instead of storing the secret directly in the repository.

## Project structure

```text
Tunnel-V4.1-New/
├─ config/
│  ├─ capabilities.json
│  └─ settings.example.json
├─ scripts/
│  ├─ tui.ps1
│  ├─ launcher.ps1
│  ├─ manager.ps1
│  ├─ settings-center.ps1
│  ├─ project-manager.ps1
│  ├─ ai-provider-manager.ps1
│  ├─ log-center.ps1
│  ├─ notifier.ps1
│  ├─ tunnel-host.ps1
│  ├─ tunnel-worker.ps1
│  └─ setup.ps1
├─ tunnel/
│  ├─ gptwork.yaml
│  └─ tunnel-client.exe
├─ run.bat
├─ setup.bat
└─ README.md
```

## Requirements

Before setup, make sure you have:

- Windows 10 or Windows 11
- PowerShell 5.1 or newer
- A working Tunnel/Control Plane account
- Your own tunnel ID
- Your own Control Plane API key
- Internet access

> The repository does **not** contain a personal tunnel ID, API key, `.env`, or private settings. You must provide your own values.

## Quick setup

### 1. Clone the repository

```bat
git clone <YOUR-GITHUB-REPOSITORY-URL>
cd Tunnel-V4.1-New
```

### 2. Create your private settings

Copy the example configuration:

```bat
copy config\settings.example.json config\settings.json
```

Then edit:

```text
config\settings.json
```

At minimum, set your own workspace path if required by your setup.

### 3. Configure the tunnel

Open:

```text
tunnel\gptwork.yaml
```

Set your own tunnel ID:

```yaml
control_plane:
  base_url: "https://api.openai.com"
  tunnel_id: "YOUR_TUNNEL_ID"
  api_key: "env:CONTROL_PLANE_API_KEY"
```

Do **not** put your real API key directly into `gptwork.yaml`.

### 4. Create the private `.env`

Create:

```text
tunnel\.env
```

Example:

```env
CONTROL_PLANE_API_KEY=YOUR_PRIVATE_API_KEY
```

Replace the placeholder with your own key.

**Never commit this file to GitHub.**

### 5. Run setup

From the project directory:

```bat
setup.bat
```

Or run the PowerShell setup directly:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\scripts\setup.ps1"
```

### 6. Start Tunnel V4.1-New

```bat
run.bat
```

The terminal UI should start and provide access to the available tunnel management functions.

## Basic controls

The TUI provides navigation for common operations. The statistics/monitoring screen uses manual refresh rather than continuously redrawing the entire screen.

Typical controls include:

| Key | Function |
|---|---|
| `R` | Refresh status |
| `S` | Stop tunnel |
| `T` | Restart tunnel |
| `A` | View approvals |
| `L` | View logs |
| `Esc` | Go back |

Available controls can vary between versions and configuration.

## Configuration and security

### Files that should remain private

These files can contain personal configuration or credentials and should **never** be committed:

```text
config/settings.json
config/projects.json
config/providers.json
tunnel/.env
.env
runtime/
logs/
```

The public package intentionally provides examples/placeholders instead of private values.

### API key handling

The recommended configuration is:

```yaml
api_key: "env:CONTROL_PLANE_API_KEY"
```

with the actual key stored locally in:

```env
CONTROL_PLANE_API_KEY=YOUR_PRIVATE_API_KEY
```

This keeps credentials outside the Git repository.

### If a secret is accidentally committed

Do not simply delete the file and assume the secret is safe. Git history may still contain it.

Immediately:

1. Revoke/rotate the exposed key.
2. Remove the secret from the repository history.
3. Create a new private key.
4. Update your local `.env`.
5. Check that `.gitignore` protects the secret files.

## Permissions

Tunnel V4.1-New can be configured so sensitive actions require approval rather than being automatically executed.

Example settings:

```json
"permissions": {
  "fileAccess": "ask",
  "terminalAccess": "ask",
  "destructiveActions": "ask",
  "sessionApproval": false,
  "alwaysAllow": false
}
```

For a public/shared computer, keep sensitive permissions restricted and review any action before allowing it.

## Troubleshooting

### PowerShell blocks the script

Run:

```bat
powershell -NoProfile -ExecutionPolicy Bypass -File ".\run.ps1"
```

or use the supplied `.bat` launcher.

### Tunnel API key error

Check that:

1. `tunnel\.env` exists.
2. `CONTROL_PLANE_API_KEY` is set.
3. `gptwork.yaml` contains `api_key: "env:CONTROL_PLANE_API_KEY"`.
4. The key is valid and has not expired/revoked.

### Tunnel ID error

Check:

```text
tunnel\gptwork.yaml
```

and replace:

```yaml
tunnel_id: "YOUR_TUNNEL_ID"
```

with your own tunnel ID.

### UI feels slow

The monitoring UI intentionally avoids continuous full-screen polling/redrawing. Use the manual refresh controls when you need updated status.

## Updating

Pull the latest repository changes:

```bat
git pull
```

Keep your private files separate from the public repository. If an update replaces an example configuration, preserve your own `config/settings.json` and `tunnel/.env`.

## Development

The project is primarily PowerShell-based. The main UI is:

```text
scripts\tui.ps1
```

Core tunnel-related scripts are located under:

```text
scripts\
```

When modifying the project, test locally before publishing changes and make sure no credentials, personal paths, tunnel IDs, logs, or runtime data are included in commits.

## Credits

**Created and maintained by POOHHUB & Zipher.**

This public package is intended as a clean starting point for users who want to configure and operate their own Tunnel V4.1-New environment.

## Disclaimer

This project is provided for legitimate development, automation, testing, and personal infrastructure use. Users are responsible for configuring their own services, credentials, permissions, and network access appropriately.
