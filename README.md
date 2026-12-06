# dotfiles

My macOS terminal setup: Ghostty, tmux and Herdr sharing
one prefix (`Ctrl+Space`), a Starship-style status line for Claude Code, and a
few small helpers. Tokyo Night throughout.

## What's here

| Path | What it is |
|---|---|
| `ghostty/config` | Ghostty: JetBrainsMono Nerd Font, translucent window, quick terminal on `cmd+``, safe paste. |
| `tmux/tmux.conf` | tmux with `C-Space` prefix, vi copy mode, popups for lazygit, yazi, btop and the helpers below, Tokyo Night status bar, TPM plugins (resurrect, continuum, yank, fingers, vim-tmux-navigator). |
| `tmux/main.sh` | Builds a `main` session: a dash window with git status for every repo under `~/Dev` and a compact CPU/memory/disk/battery strip. `prefix M`. |
| `tmux/scripts/` | The dash and status-bar scripts. `resurrect-main-only.sh` makes tmux-resurrect save only the `main` session. |
| `herdr/` | Herdr TUI config with the same prefix and keys as tmux, and `start.sh`, which starts the server and builds a workspace with Claude Code and opencode tabs if it's missing. |
| `herdr-app/` | Herdr desktop key bindings in the same style. |
| `tmux/cheatsheet.md`, `herdr/cheatsheet.md` | Key cheatsheets, opened with `prefix i`. |
| `claude/statusline-command.sh` | Claude Code status line in Starship's layout: folder, git branch and status flags, language, model, context used. No network calls. |
| `bin/atac-az` | Runs [atac](https://github.com/Julien-cpsn/ATAC) with fresh Azure tokens (ARM, Azure OpenAI, Databricks) from `az login`, held only in the process environment. |
| `bin/fx` | Runs a [fabric](https://github.com/danielmiessler/fabric) pattern on the clipboard, streams the answer and copies it back. Picks the pattern with fzf. |
| `bin/dbq` | Runs SQL on a Databricks SQL warehouse through the `databricks` CLI and writes each result as TSV. Polls slow statements instead of giving up at 50 s. |
| `zsh/.zshrc` | zsh with Starship, zoxide, fzf-tab, lazy-loaded nvm and thefuck, and a weekly-built CA bundle for machines behind a TLS-inspecting proxy. |

## Install

```
git clone https://github.com/adi-mane/dotfiles ~/dotfiles
cd ~/dotfiles && ./install.sh          # add --zsh to replace ~/.zshrc too
```

Files are symlinked into place (Herdr desktop files are copied). Anything
already there moves to `~/.dotfiles-backup/<date>/`.

The prompt glyphs come from Starship's Nerd Font preset:
`starship preset nerd-font-symbols -o ~/.config/starship.toml`.

Tools these files expect, all from Homebrew: ghostty, tmux, herdr, starship,
zoxide, fzf, fzf-tab, zsh-syntax-highlighting, zsh-autosuggestions, autoenv,
thefuck, lazygit, yazi, btop, viddy, bat, fd, jq, and a Nerd Font. TPM installs
the tmux plugins (`prefix I`).

## Licence

MIT
