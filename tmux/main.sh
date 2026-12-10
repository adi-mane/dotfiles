#!/usr/bin/env bash
# Build the `main` tmux session. Idempotent — re-running just attaches.
# Override the session name for testing:  ./main.sh scratch
set -u

S="${1:-main}"
SCRIPTS="$HOME/.config/tmux/scripts"
DEV="${DEV:-$HOME/Dev}"   # the folder whose repos the dash lists

attach() {
  if [ -n "${TMUX:-}" ]; then tmux switch-client -t "$S"
  else tmux attach-session -t "$S"; fi
}

if tmux has-session -t "=$S" 2>/dev/null; then
  # Not from prefix M: run-shell would show this over the pane.
  [ -z "${TMUX:-}" ] && echo "session '$S' already exists — attaching"
  attach; exit 0
fi

# ── 1. dash ───────────────────────────────────────────────────────────
tmux new-session -d -s "$S" -n dash -c "$DEV"
tmux send-keys -t "$S:dash" \
  "DEV='$DEV' viddy -n 30 --shell bash '$SCRIPTS/repo-status.sh'" C-m

# full-width strip along the bottom.
# btop refuses to render below 24 rows at ANY width, so it can't be a strip —
# it lives on `prefix B` instead. This is the compact equivalent.
tmux split-window -v -f -l 14 -t "$S:dash" -c "$HOME"
tmux send-keys -t "$S:dash" \
  "viddy -n 5 -t --shell bash '$SCRIPTS/sysline.sh'" C-m

tmux select-pane -t "$S:dash.1"

# ── more windows ──────────────────────────────────────────────────
# Start a shell, then type the command into it. tmux-resurrect saves a
# pane's command by finding the child of the pane's shell; a program
# launched directly as the pane process has no shell and is saved blank.
win() {
  tmux new-window -d -t "$S:" -n "$1" -c "$2"
  tmux send-keys -t "$S:$1" "$3" C-m
}
# Add your own windows, e.g.:
# win notes  "$HOME/notes"  'nvim .'
# win db     "$DEV"         'harlequin'

# Agents live in herdr, in its own Ghostty tab.
tmux select-window -t "$S:dash"
attach
