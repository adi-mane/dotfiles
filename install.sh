#!/bin/bash
# Links these dotfiles into place. Whatever is already there moves to
# ~/.dotfiles-backup/<date>/ first. Herdr desktop files are copied, not linked,
# because Herdr rewrites them when you change a setting.
#   ./install.sh          everything except ~/.zshrc
#   ./install.sh --zsh    also replace ~/.zshrc
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

place() { # place <mode link|copy> <repo path> <target>
  local src="$HERE/$2" dst="$3"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then return; fi
  if [ "$1" = copy ] && [ -f "$dst" ] && ! [ -L "$dst" ] && cmp -s "$src" "$dst"; then return; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mkdir -p "$BACKUP/$(dirname "${dst#"$HOME"/}")"
    mv "$dst" "$BACKUP/${dst#"$HOME"/}"
  fi
  mkdir -p "$(dirname "$dst")"
  if [ "$1" = link ]; then ln -s "$src" "$dst"; else cp "$src" "$dst"; fi
  echo "$1 ${dst/#$HOME/"~"}"
}

place link ghostty/config            "$HOME/.config/ghostty/config"
for f in tmux.conf main.sh cheatsheet.md; do place link "tmux/$f" "$HOME/.config/tmux/$f"; done
for f in "$HERE"/tmux/scripts/*.sh; do place link "tmux/scripts/$(basename "$f")" "$HOME/.config/tmux/scripts/$(basename "$f")"; done
for f in config.toml start.sh cheatsheet.md; do place link "herdr/$f" "$HOME/.config/herdr/$f"; done
for f in keys.json settings.json; do place copy "herdr-app/$f" "$HOME/.config/herdr-app/$f"; done
place link claude/statusline-command.sh "$HOME/.claude/statusline-command.sh"
for f in atac-az fx dbq; do place link "bin/$f" "$HOME/.local/bin/$f"; done
[ "${1:-}" = --zsh ] && place link zsh/.zshrc "$HOME/.zshrc"

[ -d "$BACKUP" ] && echo "Old files are in ${BACKUP/#$HOME/"~"}"
echo "Claude Code status line: add to ~/.claude/settings.json"
echo '  "statusLine": { "type": "command", "command": "sh ~/.claude/statusline-command.sh" }'
