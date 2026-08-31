#!/usr/bin/env bash
# Status-bar segment: repo name + branch + dirty flag for the active pane's path.
p="${1:-$PWD}"
[ -d "$p" ] || p=$(dirname "$p")
if root=$(git -C "$p" rev-parse --show-toplevel 2>/dev/null); then
  br=$(git -C "$p" symbolic-ref --short -q HEAD 2>/dev/null || echo detached)
  dirty=""
  git -C "$p" diff --quiet --ignore-submodules HEAD 2>/dev/null || dirty="*"
  [ -n "$(git -C "$p" ls-files --others --exclude-standard 2>/dev/null | head -1)" ] && dirty="${dirty}+"
  printf '%s  %s%s' "$(basename "$root")" "$br" "$dirty"
else
  printf '%s' "$(basename "$p")"
fi
