#!/usr/bin/env bash
# Installs the Claude Code session picker + desktop shortcut for the current user.
# Linux and macOS. Usage: ./install.sh   (no sudo needed)
# Windows: double-click install-windows.bat instead.
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/files"
BIN="$HOME/.local/bin"
SHARE="$HOME/.local/share/claude-picker"
MARK="# >>> claude-picker >>>"
END="# <<< claude-picker <<<"
OS="$(uname -s)"

say()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*"; }

if ! command -v python3 >/dev/null || ! python3 -c 'import sys' 2>/dev/null; then
  if [ "$OS" = "Darwin" ]; then warn "python3 is required. Run: xcode-select --install   (or: brew install python)"
  else warn "python3 is required. Install it first (e.g. sudo apt install python3)."; fi
  exit 1
fi

printf "\n\033[1;38;5;209m  ◆ Claude Session Picker\033[0m  \033[38;5;245mby\033[0m \033[1mvairag-dev\033[0m\n\n"
say "Installing files"
mkdir -p "$BIN" "$SHARE"
install -m 755 "$SRC/claude-pick"      "$BIN/claude-pick"
install -m 644 "$SRC/claude-picker.sh" "$SHARE/claude-picker.sh"

say "Hooking into shell startup"
HOOK="[ -f \"\$HOME/.local/share/claude-picker/claude-picker.sh\" ] && . \"\$HOME/.local/share/claude-picker/claude-picker.sh\""
RCS=("$HOME/.bashrc" "$HOME/.zshrc")
if [ "$OS" = "Darwin" ]; then
  touch "$HOME/.zshrc"                                  # zsh is the macOS default shell
  [ -f "$HOME/.bash_profile" ] && RCS+=("$HOME/.bash_profile")
else
  touch "$HOME/.bashrc"
fi
for rc in "${RCS[@]}"; do
  [ -f "$rc" ] || continue
  if ! grep -qF "$MARK" "$rc"; then
    printf '\n%s\n%s\n%s\n' "$MARK" "$HOOK" "$END" >> "$rc"
    echo "    added to $rc"
  else
    echo "    already in $rc"
  fi
done

if [ "$OS" = "Darwin" ]; then
  say "Creating Claude Code.app"
  APP="$HOME/Applications/Claude Code.app"
  mkdir -p "$HOME/Applications"
  rm -rf "$APP"
  osacompile -o "$APP" \
    -e 'tell application "Terminal"' \
    -e '  activate' \
    -e '  do script "claude"' \
    -e 'end tell'
  cp "$SRC/icon.icns" "$APP/Contents/Resources/applet.icns"
  touch "$APP"
  ln -sfn "$APP" "$HOME/Desktop/Claude Code"
  echo "    app: $APP  (also on Desktop, and searchable in Spotlight/Launchpad)"
else
  say "Creating app shortcut"
  APPS="$HOME/.local/share/applications"
  ICONS="$HOME/.local/share/icons"
  mkdir -p "$APPS" "$ICONS"
  install -m 755 "$SRC/claude-launch"       "$BIN/claude-launch"
  install -m 644 "$SRC/icon.svg" "$ICONS/claude-launcher.svg"
  DESKTOP_FILE="$APPS/claude-code.desktop"
  cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Type=Application
Name=Claude Code
Comment=Claude Session Picker by vairag-dev
Exec=$BIN/claude-launch
Icon=$ICONS/claude-launcher.svg
Terminal=false
Categories=Development;
StartupNotify=true
EOF
  chmod 755 "$DESKTOP_FILE"
  command -v update-desktop-database >/dev/null && update-desktop-database "$APPS" 2>/dev/null || true

  DESK="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
  if [ -d "$DESK" ]; then
    cp "$DESKTOP_FILE" "$DESK/claude-code.desktop"
    chmod 755 "$DESK/claude-code.desktop"
    command -v gio >/dev/null && gio set "$DESK/claude-code.desktop" metadata::trusted true 2>/dev/null || true
    echo "    desktop icon: $DESK/claude-code.desktop"
  fi
fi

if ! command -v claude >/dev/null && [ ! -x "$BIN/claude" ]; then
  warn "Claude Code itself is not installed on this machine."
  warn "Install it with:  curl -fsSL https://claude.ai/install.sh | bash"
fi

say "Done. Open a new terminal, then type: claude   (or click the Claude Code icon)"
[ "$OS" = "Darwin" ] || echo "    If the desktop icon shows a warning: right-click it -> Allow Launching."
