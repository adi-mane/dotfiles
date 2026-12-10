#!/usr/bin/env bash
# Git status across every repo under $DEV (default ~/Dev).

# Runs every 30 s over every repo: don't refresh or lock their .git/index.
export GIT_OPTIONAL_LOCKS=0

ROOT="${DEV:-$HOME/Dev}"
B=$'\e[1m'; DIM=$'\e[2m'; BLU=$'\e[38;5;111m'; GRN=$'\e[38;5;150m'
ORG=$'\e[38;5;215m'; RED=$'\e[38;5;210m'; RST=$'\e[0m'

printf '%s\n\n' "${B}${BLU}  REPOS${RST}  ${DIM}$(basename "$ROOT")${RST}"

fd -H -u -t d -d 3 '^\.git$' "$ROOT" 2>/dev/null \
 | sed 's|/\.git/*$||' \
 | sort \
 | while IFS= read -r repo; do
     name=${repo#"$ROOT"/}
     branch=$(git -C "$repo" symbolic-ref --short -q HEAD 2>/dev/null || echo detached)

     st=$(git -C "$repo" status --porcelain 2>/dev/null)
     mod=$(grep -c '^[^?!]' <<<"$st")   # any tracked change, unmerged and type changes too
     unt=$(grep -c '^??' <<<"$st")

     ahead=0; behind=0
     if up=$(git -C "$repo" rev-parse --abbrev-ref '@{upstream}' 2>/dev/null); then
       read -r behind ahead < <(git -C "$repo" rev-list --left-right --count "$up...HEAD" 2>/dev/null)
     fi

     when=$(git -C "$repo" log -1 --format='%cr' 2>/dev/null | sed 's/ ago//')
     [ -z "$when" ] && when='no commits'

     state=""
     [ "$mod"    -gt 0 ] && state+="${ORG}${mod}M${RST} "
     [ "$unt"    -gt 0 ] && state+="${RED}${unt}?${RST} "
     [ "${ahead:-0}"  -gt 0 ] && state+="${GRN}↑${ahead}${RST} "
     [ "${behind:-0}" -gt 0 ] && state+="${BLU}↓${behind}${RST} "
     [ -z "$state" ] && state="${DIM}clean${RST}"

     printf '  %-28s %s%-14s%s %-24b %s%s%s\n' \
       "$name" "$DIM" "$branch" "$RST" "$state" "$DIM" "$when" "$RST"
   done
