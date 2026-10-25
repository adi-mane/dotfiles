# tmux Cheatsheet

Prefix: **`C-Space`** (Ctrl+Space)

---

## Sessions

| Action | Key |
|---|---|
| New session | `tmux new -s <name>` |
| List sessions | `tmux ls` |
| Attach to session | `tmux attach -t <name>` |
| Detach from session | `prefix d` |
| Kill session | `tmux kill-session -t <name>` |
| Rename session | `prefix $` |
| Switch sessions (interactive) | `prefix s` |

---

## Windows

| Action | Key |
|---|---|
| New window (current dir) | `prefix c` |
| Next window | `prefix C-l` |
| Previous window | `prefix C-h` |
| Last window (toggle) | `prefix Space` |
| Go to window by number | `prefix <n>` |
| Rename window | `prefix ,` |
| Kill window (no confirm) | `prefix X` |
| List windows | `prefix w` |

---

## Panes

| Action | Key |
|---|---|
| Split horizontal (side by side) | `prefix \|` |
| Split vertical (top/bottom) | `prefix -` |
| Navigate left | `C-h` *(no prefix)* |
| Navigate down | `C-j` *(no prefix)* |
| Navigate up | `C-k` *(no prefix)* |
| Navigate right | `C-l` *(no prefix)* |
| Resize left | `prefix H` |
| Resize down | `prefix J` |
| Resize up | `prefix K` |
| Resize right | `prefix L` |
| Zoom/unzoom pane | `prefix z` |
| Show pane numbers | `prefix q` |
| Kill pane (no confirm) | `prefix x` |
| Move pane (break out to window) | `prefix !` |
| Rotate panes | `prefix C-o` |

---

## Popups & Session

| Action | Key |
|---|---|
| lazygit (current repo) | `prefix G` |
| yazi file manager | `prefix O` |
| Scratch shell | `prefix E` |
| btop (full) | `prefix B` |
| fabric picker (`fx`) | `prefix A` |
| atac-az | `prefix W` |
| This cheatsheet | `prefix i` |
| Jump-to-link/path hints (tmux-fingers) | `prefix F` |
| Rebuild/attach `main` session | `prefix M` |

Popups close on exit — nothing to clean up.

---

## Copy Mode (vi)

| Action | Key |
|---|---|
| Enter copy mode | `prefix Enter` |
| Exit copy mode | `Escape` or `q` |
| Start selection | `v` |
| Rectangle selection | `C-v` |
| Copy selection | `y` |
| Start of line | `H` |
| End of line | `L` |
| Scroll up/down | `C-u` / `C-d` |
| Search forward | `/` |
| Search backward | `?` |
| Next/prev match | `n` / `N` |

---

## Misc

| Action | Key |
|---|---|
| Reload config | `prefix r` |
| Command prompt | `prefix :` |
| Show key bindings (in pane) | `prefix ?` |
| List all key bindings | `tmux list-keys` |
| Clock | `prefix t` |
| Paste buffer | `prefix ]` |

---

## Plugins (TPM)

| Action | Key |
|---|---|
| Install plugins | `prefix I` |
| Update plugins | `prefix U` |
| Uninstall removed plugins | `prefix alt+u` |
| Save session (resurrect) | `prefix C-s` |
| Restore session (resurrect) | `prefix C-r` |

Session auto-saves every **10 min** and restores on `tmux` start (tmux-continuum).

---

## Quick Reference: Prefix vs No-Prefix

| No prefix needed | |
|---|---|
| `C-h/j/k/l` | Move between panes (and nvim splits) |

| After `C-Space` | |
|---|---|
| `G` `O` `E` `B` `A` `W` | Popup: lazygit / yazi / shell / btop / fx / atac-az |
| `i` | This cheatsheet (same key in herdr) |
| `F` | Jump-to-link hints |
| `M` | Rebuild or attach `main` |
| `\|` `-` | Split pane |
| `c` | New window |
| `x` `X` | Kill pane / window |
| `z` | Zoom pane |
| `Space` | Last window |
| `Enter` | Copy mode |
| `r` | Reload config |
| `$` `,` | Rename session / window |
