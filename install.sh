#!/usr/bin/env bash
# Copies the compactor into ~/.local/bin and prints the autostart line to add.
set -euo pipefail
dest="${HOME}/.local/bin"
mkdir -p "$dest"
here="$(cd "$(dirname "$0")" && pwd)"
install -m 755 "$here/bin/hypr-compact-workspaces" "$dest/"
install -m 644 "$here/bin/hypr-workspace-gap.jq" "$dest/"
echo "Installed to $dest"
echo "Start it at login, for example in your Hyprland config:"
echo "  exec-once = $dest/hypr-compact-workspaces"
echo "or with the Lua config:"
echo "  hl.exec_cmd(\"sh -c 'exec \$HOME/.local/bin/hypr-compact-workspaces'\")"
