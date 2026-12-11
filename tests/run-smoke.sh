#!/usr/bin/env bash
# Boots this checkout as the Neovim config (not ~/.config/nvim) and runs tests/smoke.lua.
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
cfg=$(mktemp -d)
trap 'rm -rf "$cfg"' EXIT
ln -s "$repo" "$cfg/nvim"

export XDG_CONFIG_HOME="$cfg"
cd "$repo"
if [[ "${1:-}" == "--restore" ]]; then
    nvim --headless "+Lazy! restore" +qa
fi
nvim --headless -c "luafile tests/smoke.lua"
