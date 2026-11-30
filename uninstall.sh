#!/usr/bin/env bash
# Removes the Claude Code session picker and shortcut (Linux / macOS).
# Your Claude sessions are not touched.
set -uo pipefail

rm -f "$HOME/.local/bin/claude-pick" "$HOME/.local/bin/claude-launch"
rm -rf "$HOME/.local/share/claude-picker"

if [ "$(uname -s)" = "Darwin" ]; then
  rm -rf "$HOME/Applications/Claude Code.app"
  rm -f "$HOME/Desktop/Claude Code"
else
  DESK="$(xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop")"
  rm -f "$HOME/.local/share/icons/claude-launcher.svg" \
        "$HOME/.local/share/applications/claude-code.desktop" \
        "$DESK/claude-code.desktop"
  command -v update-desktop-database >/dev/null && update-desktop-database "$HOME/.local/share/applications" 2>/dev/null
fi

for rc in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.bash_profile"; do
  # -i.bak works with both GNU sed (Linux) and BSD sed (macOS)
  [ -f "$rc" ] && sed -i.bak '/# >>> claude-picker >>>/,/# <<< claude-picker <<</d' "$rc" && rm -f "$rc.bak"
done
echo "Claude picker removed. Open a new terminal for it to take effect."
