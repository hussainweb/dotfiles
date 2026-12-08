#!/usr/bin/env bash
# Render this chezmoi source for one machine profile without touching the
# real home directory: init answers the prompts from the arguments, then
# apply --dry-run evaluates every template, modify_ script and run_ script
# body. A template error fails the run.
#
# Usage: .github/ci/render.sh STACK PERSONAL WORK
#   e.g. .github/ci/render.sh full true true
# Runs locally too; nothing outside a temporary directory is written.
set -euo pipefail

stack=${1:?stack}
personal=${2:?personal true|false}
work=${3:?work true|false}

src=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# A throwaway home, so templates that stat or read ~ see a fresh machine.
export HOME="$tmp/home"
export XDG_CONFIG_HOME="$HOME/.config" XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state" XDG_CACHE_HOME="$HOME/.cache"
unset XDG_RUNTIME_DIR
mkdir -p "$HOME"

# The fake op goes first on PATH: templates read secrets through it.
export PATH="$src/.github/ci:$PATH"

chezmoi=(chezmoi --source "$src" --no-tty)

echo "::group::init stack=$stack personal=$personal work=$work"
# The *Once prompts in .chezmoi.toml.tmpl take an answer already in the config
# instead of asking, so seed one; init then regenerates it from the template.
mkdir -p "$XDG_CONFIG_HOME/chezmoi"
cat >"$XDG_CONFIG_HOME/chezmoi/chezmoi.toml" <<TOML
[data]
  personal = $personal
  work = $work
  stack = "$stack"
  email = "ci@example.com"
  proxmox_endpoint = "https://proxmox.example.com:8006/api2/json"
TOML
"${chezmoi[@]}" init </dev/null
"${chezmoi[@]}" data --format yaml | sed -n '/^[a-z_]*:/p' | head -20
echo "::endgroup::"

# Externals are git clones and downloads; they say nothing about templates.
"${chezmoi[@]}" apply --dry-run --force --exclude=externals
echo "rendered: stack=$stack personal=$personal work=$work"
