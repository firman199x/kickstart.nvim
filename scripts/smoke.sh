#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

# Basic startup smoke test for the kickstart configuration.
cd -- "$repo_root"
nvim --headless -u init.lua '+qa'
echo "Startup smoke test passed."
