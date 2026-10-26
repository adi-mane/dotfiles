#!/bin/sh
# Claude Code status line — mirrors a Starship-style prompt
#
# Segments follow Starship's default order: directory, git branch, git status,
# language modules; then Claude-specific model and context. Nerd Font glyphs
# match ~/.config/starship.toml. No network calls; git uses --no-optional-locks.
input=$(cat)

eval "$(echo "$input" | jq -r '
  @sh "cwd=\(.workspace.current_dir // .cwd // "")",
  @sh "model=\(.model.display_name // "")",
  @sh "used=\(.context_window.used_percentage // "")"')"
[ -z "$cwd" ] && cwd=$(pwd)

# Nerd Font glyphs as UTF-8 bytes
g_branch=$(printf '\357\220\230')   # U+F418 (starship.toml)
g_py=$(printf '\356\210\265')       # U+E235 (starship.toml)
g_node=$(printf '\356\234\230')     # U+E718
g_rust=$(printf '\363\261\230\227') # U+F1617

R='\033[0m'
CYAN='\033[1;36m'; PURPLE='\033[1;35m'; RED='\033[1;31m'
YELLOW='\033[1;33m'; GREEN='\033[1;32m'; DIM='\033[2m'

# Directory: ~ for home, truncate to last 3 components like Starship
d=$cwd
case "$d" in "$HOME") d="~" ;; "$HOME"/*) d="~${d#"$HOME"}" ;; esac
n=$(printf '%s' "$d" | awk -F/ '{print NF}')
if [ "$n" -gt 4 ]; then
  d="…/$(printf '%s' "$d" | awk -F/ '{print $(NF-2)"/"$(NF-1)"/"$NF}')"
fi
printf "${CYAN}%s${R}" "$d"

# Git branch + status
if git -C "$cwd" --no-optional-locks rev-parse --git-dir >/dev/null 2>&1; then
  st=$(git -C "$cwd" --no-optional-locks status --porcelain -b 2>/dev/null)
  head=$(printf '%s\n' "$st" | sed -n '1s/^## //p')
  branch=${head%%...*}
  branch=${branch%% *}
  case "$branch" in "No") branch="HEAD" ;; esac
  printf " on ${PURPLE}%s %s${R}" "$g_branch" "$branch"

  files=$(printf '%s\n' "$st" | sed 1d)
  flags=""
  has() { printf '%s\n' "$files" | grep -Eq "$1" && flags="$flags$2"; }
  has '^(UU|AA|DD|AU|UA|DU|UD)' '='
  has '^\?\?' '?'
  git -C "$cwd" --no-optional-locks rev-parse --verify -q refs/stash >/dev/null 2>&1 && flags="$flags\$"
  has '^.[MT]' '!'
  has '^[MTAC]' '+'
  has '^R' '»'
  has '^(.D|D)' '✘'
  ahead=$(printf '%s' "$head" | sed -n 's/.*ahead \([0-9]*\).*/\1/p')
  behind=$(printf '%s' "$head" | sed -n 's/.*behind \([0-9]*\).*/\1/p')
  if [ -n "$ahead" ] && [ -n "$behind" ]; then flags="$flags⇕"
  elif [ -n "$ahead" ]; then flags="$flags⇡"
  elif [ -n "$behind" ]; then flags="$flags⇣"; fi
  [ -n "$flags" ] && printf " ${RED}[%s]${R}" "$flags"
fi

# Language modules (file detection only, no version calls, for speed)
for f in pyproject.toml requirements.txt .python-version setup.py Pipfile; do
  [ -e "$cwd/$f" ] && { printf " via ${YELLOW}%s${R}" "$g_py"; break; }
done
[ -e "$cwd/package.json" ] && printf " via ${GREEN}%s${R}" "$g_node"
[ -e "$cwd/Cargo.toml" ] && printf " via ${RED}%s${R}" "$g_rust"

# Claude-specific
[ -n "$model" ] && printf " ${DIM}|${R} \033[36m%s${R}" "$model"
[ -n "$used" ] && printf " ${DIM}|${R} ctx \033[33m%.0f%%${R}" "$used"

printf "\n"
