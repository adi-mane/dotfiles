#!/usr/bin/env bash
# Start or attach herdr, building the `main` workspace if it's missing.
# Idempotent: herdr restores its own saved workspaces (and resumes Claude,
# opencode and Copilot sessions), so this only adds what isn't there.
# Test against a throwaway session:  ./start.sh --session test
set -u

H=(herdr "$@")
WORKDIR="${HERDR_WORKDIR:-$HOME/Dev}"   # folder the workspace opens in
LABEL="${HERDR_WORKSPACE:-main}"
# Tabs of the workspace: label and the command typed into it.
TABS=("claude:claude" "opencode:opencode")

# 1. Server. Started headless so the layout can be built before attaching.
if ! "${H[@]}" workspace list >/dev/null 2>&1; then
  (nohup "${H[@]}" server >/dev/null 2>&1 &)
  for _ in $(seq 40); do
    "${H[@]}" workspace list >/dev/null 2>&1 && break
    sleep 0.25
  done
fi

# 2. Layout. A workspace counts as present by its label.
if ! "${H[@]}" workspace list |
     jq -e --arg l "$LABEL" '.result.workspaces[] | select(.label == $l)' >/dev/null; then
  first="${TABS[0]}"
  ws=$("${H[@]}" workspace create --cwd "$WORKDIR" --label "$LABEL" --no-focus)
  wid=$(jq -r '.result.workspace.workspace_id' <<<"$ws")
  "${H[@]}" tab rename "$(jq -r '.result.tab.tab_id' <<<"$ws")" "${first%%:*}" >/dev/null
  "${H[@]}" pane run "$(jq -r '.result.root_pane.pane_id' <<<"$ws")" "${first#*:}" >/dev/null
  for t in "${TABS[@]:1}"; do
    tab=$("${H[@]}" tab create --workspace "$wid" --cwd "$WORKDIR" --label "${t%%:*}" --no-focus)
    "${H[@]}" pane run "$(jq -r '.result.root_pane.pane_id' <<<"$tab")" "${t#*:}" >/dev/null
  done
  "${H[@]}" workspace focus "$wid" >/dev/null
fi

# 3. Attach.
if [ -t 1 ]; then exec "${H[@]}"; fi
