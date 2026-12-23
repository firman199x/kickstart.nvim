#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

# Measure Neovim startup time for this configuration.
tmpfile="$(mktemp)"
cd -- "$repo_root"
nvim --headless -u init.lua --startuptime "$tmpfile" '+qa'
echo "Startup profile written to: $tmpfile"
tail -n 5 "$tmpfile"
