#!/usr/bin/env bash
# Regenerate the README GIFs: demo/record.sh [scene...]
# Needs bubblewrap (Linux), asciinema 3+, agg, the plugins installed by setup.sh, and the linters.
# Runs in a throwaway HOME, so your own files, history and undo stay untouched.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
plugins="${PLUGINS:-$HOME/.vim}"
for tool in bwrap asciinema agg vim; do
  command -v "$tool" >/dev/null || { echo "missing: $tool" >&2; exit 1; }
done

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

declare -A files=(
  [navigation]="" [completion]="shop/main.py" [lint]="messy.py"
  [kubernetes]="deploy.yaml" [snippets]="shop/main.py"
)
scenes=("$@")
[ $# -gt 0 ] || scenes=(navigation completion lint kubernetes snippets)

for scene in "${scenes[@]}"; do
  home="$work/$scene"
  mkdir -p "$home/.vim" "$home/tmp"
  ln -s "$plugins/plugged" "$plugins/autoload" "$home/.vim/"
  cp "$root/.vimrc" "$home/.vimrc"
  cp -R "$root/demo/project" "$home/project"
  cp "$root/demo/demo.vim" "$home/demo.vim"
  # Mount the throwaway HOME on /mnt so no real paths show up in the GIF.
  bwrap --dev-bind / / --bind "$home" /mnt --chdir /mnt/project \
    --setenv HOME /mnt --setenv TMPDIR /mnt/tmp --setenv SCENE "$scene" \
    --setenv TERM xterm-256color --setenv COLORTERM truecolor \
    --unsetenv WAYLAND_DISPLAY \
    asciinema rec --quiet --headless --overwrite --window-size 100x28 \
    --command "vim -N -i NONE --cmd 'source /mnt/demo.vim' ${files[$scene]}" \
    /mnt/full.cast
  # Stop at the last editor frame, before Vim leaves the alternate screen.
  awk '/\[\?1049l/ { exit } { print }' "$home/full.cast" >"$work/$scene.cast"
  agg --quiet --font-size 16 --idle-time-limit 2 "$work/$scene.cast" "$root/demo/gif/$scene.gif"
  echo "demo/gif/$scene.gif"
done
