#!/usr/bin/env bash
# Status-bar segment: repo name + branch + dirty flag for the active pane's path.
# Runs every few seconds: don't refresh or lock .git/index (that collides with
# your own git commands as "index.lock: File exists").
export GIT_OPTIONAL_LOCKS=0
p="${1:-$PWD}"
[ -d "$p" ] || p=$(dirname "$p")
if root=$(git -C "$p" rev-parse --show-toplevel 2>/dev/null); then
  br=$(git -C "$p" symbolic-ref --short -q HEAD 2>/dev/null || echo detached)
  dirty=""
  git -C "$p" diff --quiet --ignore-submodules HEAD 2>/dev/null || dirty="*"
  [ -n "$(git -C "$p" ls-files --others --exclude-standard 2>/dev/null | head -1)" ] && dirty="${dirty}+"
  # U+E0A0 (powerline branch) as UTF-8 bytes, so it can't be stripped from the file.
  printf '%s %s %s%s' "$(basename "$root")" $'\xee\x82\xa0' "$br" "$dirty"
else
  printf '%s' "$(basename "$p")"
fi
