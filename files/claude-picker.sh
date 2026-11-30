# Claude Code session picker — sourced from ~/.bashrc / ~/.zshrc (Linux & macOS).
# `claude` with no arguments shows the picker; with arguments it behaves normally.
# `command claude` always skips the picker.
claude() {
  if [ $# -eq 0 ] && [ -t 0 ] && [ -t 1 ]; then
    python3 "$HOME/.local/bin/claude-pick"
  else
    command claude "$@"
  fi
}
