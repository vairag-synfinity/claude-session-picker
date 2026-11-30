<p align="center">
  <img src="https://raw.githubusercontent.com/vairag-synfinity/claude-session-picker/main/files/icon.png" width="110" alt="Claude Session Picker icon">
</p>

<h1 align="center">Claude Session Picker</h1>

<p align="center">
  A fast, keyboard-driven startup menu for <a href="https://docs.claude.com/en/docs/claude-code">Claude Code</a>.<br>
  Type <code>claude</code>, pick a conversation from <b>any</b> project, and you're straight back in.
</p>

<p align="center">
  <a href="https://www.npmjs.com/package/claude-session-picker"><img src="https://img.shields.io/npm/v/claude-session-picker?color=d97757&label=npm" alt="npm"></a>
  <img src="https://img.shields.io/badge/platform-Linux%20%7C%20macOS%20%7C%20Windows-444" alt="platforms">
  <img src="https://img.shields.io/badge/license-MIT-444" alt="MIT">
  <img src="https://img.shields.io/badge/by-vairag--dev-d97757" alt="by vairag-dev">
</p>

<p align="center">
  <img src="https://raw.githubusercontent.com/vairag-synfinity/claude-session-picker/main/docs/screenshot.png" width="820" alt="Claude Session Picker screenshot">
</p>

## Features

- **All your sessions in one list**, from every project, newest first, with folder and age.
- **Arrow-key navigation**: `↑ ↓`, `PgUp/PgDn`, `Home/End`, or type a number to jump.
- **Live search**: press `/` and type to filter by title, folder or first message.
- **Resume in the right place.** The session reopens in the folder it was started in.
- **New session** in the current folder, or pick a project folder (git and node projects are detected).
- **Bulk delete.** Mark sessions with `space`, press `d`, and confirm. They go to the Trash / Recycle Bin, so they can be restored.
- **Desktop shortcut** with its own icon, on Linux, macOS and Windows.
- **Stays out of your way.** `claude <args>` works exactly as before; the menu only shows for a bare `claude`.

## Install

Requires [Claude Code](https://docs.claude.com/en/docs/claude-code), **Python 3** and Node.js.

```bash
npm i -g claude-session-picker
```

Setup runs automatically during the install. Then open a **new** terminal and type `claude`, or click the **Claude Code** shortcut.

<details>
<summary>Other ways to install</summary>

- **One-off with npx** (no global package): `npx claude-session-picker`
- **Without Node:** download this repo, then run `./install.sh` (Linux/macOS) or double-click `install-windows.bat` (Windows).
- If your npm blocks install scripts (`--ignore-scripts`, or a newer npm asking you to approve scripts), run `npx claude-session-picker` once to finish setup.
- To install the package **without** running setup, set `CLAUDE_SESSION_PICKER_SKIP=1`.

</details>

| OS | Hooks into | Shortcut |
|---|---|---|
| Linux | `~/.bashrc`, `~/.zshrc` | Desktop + app menu (first time: right-click → *Allow Launching*) |
| macOS | `~/.zshrc` (+ `~/.bash_profile` if present) | `~/Applications/Claude Code.app` + Desktop |
| Windows | PowerShell profile (5 and 7) | Desktop + Start Menu |

Everything is per-user, so no root/admin is needed. On Windows the installer sets the PowerShell execution policy to `RemoteSigned` for the current user, so the profile can load. Use **PowerShell** (not `cmd`) on Windows.

## Keys

| Key | Action |
|---|---|
| `↑` `↓` / `j` `k` | Move |
| `PgUp` `PgDn` `Home` `End` | Jump |
| `1`–`9`… | Jump to session number |
| `Enter` | Resume selected session |
| `/` | Search (`Esc` clears) |
| `space` | Mark / unmark |
| `d` / `Del` | Delete selected or marked sessions (asks first) |
| `n` | New session in the current folder |
| `p` | New session in a project folder |
| `r` | Open Claude Code's built-in resume list |
| `q` / `Esc` | Quit |

## Commands

```bash
npx claude-session-picker            # set up (same as "install")
npx claude-session-picker pick       # open the menu once, without installing
npx claude-session-picker uninstall  # remove it (your sessions are kept)
command claude                       # bash/zsh: skip the menu once
```

If you installed it globally, also run `npm uninstall -g claude-session-picker` after uninstalling.

Set `CLAUDE_PICKER_SIMPLE=1` for a plain numbered prompt instead of the full-screen menu. `NO_COLOR` is respected.

## Requirements: Python 3

- **Linux:** usually preinstalled (`sudo apt install python3`)
- **macOS:** `xcode-select --install` or `brew install python`
- **Windows:** `winget install Python.Python.3.12`

## Disclaimer

Unofficial community tool, not affiliated with or endorsed by Anthropic. "Claude" is a trademark of Anthropic.

## License

MIT © [vairag-dev](https://github.com/vairag-synfinity)
