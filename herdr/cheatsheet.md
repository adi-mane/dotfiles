# herdr Cheatsheet

Prefix: **`C-Space`** (Ctrl+Space), same as tmux. herdr 0.9.5.
In herdr: `prefix i` opens this file, `prefix ?` shows herdr's own key list.

Setup: tmux (`t`) in one Ghostty tab for the dash and editors. herdr (`h`) in
another tab for every agent, local and remote. Switch with `cmd+1` / `cmd+2`.
Don't run herdr inside tmux any more: both use `C-Space`, so tmux would
catch it.

| herdr | tmux equivalent |
|---|---|
| workspace (one per project) | session |
| tab | window |
| pane | pane |

---

## Start, leave, come back

| Action | Key / command |
|---|---|
| Start or attach (builds `main` if missing) | `h` |
| Plain attach | `herdr` |
| Detach (agents keep running) | `prefix d` (or `prefix q`) |
| Is the server running? | `herdr status` |
| Stop everything | `herdr server stop` |
| Reload config | `prefix r` (or `herdr server reload-config`) |
| Check config after editing | `herdr config check` |

The server outlives the Ghostty tab and tmux. After a reboot, `h` starts it
again; herdr restores its workspaces and resumes the Claude, opencode and
Copilot conversations that were in them.

---

## Workspaces (projects)

| Action | Key |
|---|---|
| New workspace (asks for a name) | `prefix N` |
| Workspace picker | `prefix w` |
| Jump to workspace 1..9 | `ctrl+alt+1..9` (no prefix) |
| Rename workspace | `prefix $` |
| Close workspace (confirms) | `prefix D` |
| New git worktree workspace | `prefix ctrl+g` |
| Toggle sidebar | `prefix b` |

---

## Tabs

| Action | Key |
|---|---|
| New tab (no name prompt) | `prefix c` |
| Next / previous tab | `prefix n` / `prefix p` |
| Go to tab 1..9 | `prefix 1..9` |
| Rename tab | `prefix ,` (or `prefix T`) |
| Close tab | `prefix X` |

---

## Panes

| Action | Key |
|---|---|
| Split side by side | `prefix \|` (or `prefix v`) |
| Split stacked | `prefix -` |
| Move between panes | `prefix h j k l` |
| Cycle panes | `prefix Tab` / `prefix Shift-Tab` |
| Resize by a step | `prefix H J K L` |
| Resize mode (hjkl, Esc to leave) | `prefix R` |
| Zoom toggle | `prefix z` |
| Close pane | `prefix x` |
| Rename pane | `prefix P` |
| Scrollback in an editor (tmux copy mode) | `prefix Enter` (or `prefix e`) |

Unlike tmux, `C-h/j/k/l` without the prefix are NOT bound: agent TUIs use them.
Mouse works: click panes and tabs, drag borders, wheel scrolls. Selecting text
copies it.

---

## Agents

| Action | Key |
|---|---|
| Jump to the agent that just pinged you | `prefix o` |
| Next agent | `prefix a` |
| Focus agent row 1..9 in the sidebar | `prefix alt+1..9` |
| Navigate mode | `prefix g` |

Sidebar symbols show each agent's state: blocked (needs you), working, done,
idle. When an agent finishes or needs approval while you're in another
Ghostty tab, macOS shows a notification (`delivery = "terminal"`), and herdr
plays a sound.

Start an agent: open a tab (`prefix c`) and type `claude`, `opencode` or
`copilot`. Status comes from the herdr integrations (claude v11, opencode
v13, copilot v4: `herdr integration status`).

---

## Popups (same letters as tmux)

| Popup | Key |
|---|---|
| lazygit (focused pane's folder) | `prefix G` |
| yazi | `prefix O` |
| Shell | `prefix E` |
| btop | `prefix B` |
| fabric picker (`fx`) | `prefix A` |
| atac-az | `prefix W` |
| This cheatsheet | `prefix i` |

---

## Remote machines

A saved machine (`herdr machine list`) runs its agents on the herdr server
there, and they keep running if SSH drops. `<box>` is the machine's name.

| Action | Command |
|---|---|
| Is it reachable? | `herdr machine status` |
| Attach to its herdr | `herdr --remote <box>` |
| Re-authenticate | `herdr machine reconnect <box>` |
| List its agents from here | `herdr --machine <box> agent list` |

---

## CLI (scripting, or for Claude to drive)

| Action | Command |
|---|---|
| Workspaces / tabs / panes | `herdr workspace list`, `herdr tab list`, `herdr pane list` |
| Agents and their state | `herdr agent list` |
| Read an agent's screen | `herdr agent read <name>` |
| Send a prompt and wait | `herdr agent prompt <name> "..." --wait` |
| Run a command in a pane | `herdr pane run <pane_id> "<cmd>"` |

---

## Files

- Config: `~/.config/herdr/config.toml`
- Launcher: `~/.config/herdr/start.sh` (alias `h`); edit `TABS=` to change the
  workspace tabs
- Saved layout: `~/.config/herdr/session.json`
- Logs: `~/.config/herdr/herdr*.log`
