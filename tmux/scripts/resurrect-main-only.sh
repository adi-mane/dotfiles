#!/usr/bin/env bash
# tmux-resurrect post-save-layout hook: keep only the `main` session in the save file,
# so continuum restores main and nothing else.
# If main isn't running at save time, the previous save is copied over this one, so
# resurrect sees no change and `last` keeps pointing at a layout that has main.
f="$1"
keep="main"
last="$(dirname "$f")/last"

if ! awk -F'\t' -v s="$keep" '($1=="pane" || $1=="window") && $2==s {found=1} END {exit !found}' "$f"; then
  [ -e "$last" ] && cat "$last" > "$f"
  exit 0
fi

awk -F'\t' -v OFS='\t' -v s="$keep" '
  $1=="pane" || $1=="window" { if ($2==s) print; next }
  $1=="state"                { print "state", s, s; next }
  $1=="grouped_session"      { next }
                             { print }
' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
