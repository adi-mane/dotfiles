# ===== PATH Configuration =====
# Homebrew Configuration
export HOMEBREW_PREFIX="/opt/homebrew"
export HOMEBREW_CELLAR="/opt/homebrew/Cellar"
export HOMEBREW_REPOSITORY="/opt/homebrew"
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
export MANPATH="/opt/homebrew/share/man:$MANPATH"
export INFOPATH="/opt/homebrew/share/info:$INFOPATH"

# Your own scripts come before Homebrew's, so ~/.local/bin/fx isn't shadowed by
# Homebrew's fx (a JSON viewer) if that is ever installed.
export PATH="$HOME/.local/bin:$HOME/go/bin:$PATH"

# ===== Starship Prompt =====
eval "$(starship init zsh)"

# ===== Zoxide for Directory Navigation =====
eval "$(zoxide init zsh)"

# ===== Zsh Configuration =====
setopt autocd
setopt correct            # commands only; correctall also "corrects" file arguments

# History: macOS's /etc/zshrc keeps only 1000 entries.
HISTFILE=$HOME/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_dups

# ===== Security and Certificates =====
# Refresh the CA bundle at most once a week instead of on every shell (~0.5s each).
# It holds the macOS roots plus any CA in the System keychain (a corporate
# TLS-inspecting proxy installs its CA there), and every TLS client below
# (and git, pip) points at it.
# Force a rebuild any time with: rm ~/.mac-ca-roots && exec zsh
if [[ ! -f $HOME/.mac-ca-roots || -n $(find $HOME/.mac-ca-roots -mtime +7 2>/dev/null) ]]; then
  # Build into a temp file of this shell's own (shells started together, as in a
  # tmux restore, used to interleave writes into one shared .tmp) and swap it in
  # with mv, which is atomic, only if every certificate in it is complete.
  () {
    local tmp begins ends
    tmp=$(mktemp "$HOME/.mac-ca-roots.XXXXXX") || return
    (security find-certificate -a -p /System/Library/Keychains/SystemRootCertificates.keychain && \
     security find-certificate -a -p /Library/Keychains/System.keychain) > $tmp 2>/dev/null
    begins=$(grep -c 'BEGIN CERTIFICATE' $tmp) ends=$(grep -c 'END CERTIFICATE' $tmp)
    if (( begins > 0 && begins == ends )); then
      chmod 644 $tmp && mv -f $tmp $HOME/.mac-ca-roots
    else
      rm -f $tmp
    fi
  }
fi

export REQUESTS_CA_BUNDLE="$HOME/.mac-ca-roots"   # python requests, az CLI
export SSL_CERT_FILE="$HOME/.mac-ca-roots"        # OpenSSL/LibreSSL (curl), Go (fabric, databricks), python ssl, httpx
export NODE_EXTRA_CA_CERTS="$HOME/.mac-ca-roots"  # node, npm, bun
export UV_SYSTEM_CERTS=True                       # uv reads the keychain directly (was UV_NATIVE_TLS, deprecated)
export ATAC_MAIN_DIR="$HOME/api-collections"   # atac collections; run `atac-az` for Azure tokens
# ===== Plugins =====
# zsh-autosuggestions and zsh-syntax-highlighting wrap widgets, so they load at
# the end of this file, after fzf-tab.

# Zsh Interactive CD (https://github.com/changyuheng/zsh-interactive-cd)
[ -f ~/zsh-interactive-cd.zsh ] && source ~/zsh-interactive-cd.zsh

# Zplug — removed 2026-08-27: was costing ~0.26s/shell with zero plugins declared.
# To bring it back, restore these two lines and add your `zplug "..."` entries:
#   export ZPLUG_HOME=/opt/homebrew/opt/zplug
#   source $ZPLUG_HOME/init.zsh

# Autoenv for Automatic Environment Activation
source /opt/homebrew/opt/autoenv/activate.sh

# Thefuck Command Fixer — lazy: `thefuck --alias` costs ~0.65s (Python startup),
# so pay it on first use instead of every shell.
fuck() { unfunction fuck; eval $(thefuck --alias); fuck "$@"; }

# ===== Aliases =====
alias t='~/.config/tmux/main.sh'      # build or attach the tmux `main` session
alias h='~/.config/herdr/start.sh'    # start or attach herdr
if [ -f ~/.zsh_aliases ]; then
    source ~/.zsh_aliases
fi

# ===== fzf shell integration (Ctrl+R history, Ctrl+T file search) =====
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# ===== Completions =====
# Fabric + any custom completions in ~/.zsh/completions/, and Homebrew's (gh, fd,
# bat, starship...), which `brew shellenv` would add but the exports above don't.
fpath=(~/.zsh/completions /opt/homebrew/share/zsh/site-functions $fpath)
# Rebuild the completion dump (with its security audit) at most once a day;
# otherwise load the cached dump with -C. Saves ~0.8s/shell.
# Force a rebuild after installing new completions: rm -f ~/.zcompdump && exec zsh
autoload -Uz compinit
# The (#q...) glob qualifier needs extendedglob; without it the test is always
# true and the full compinit runs every time.
() {
  setopt localoptions extendedglob
  if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then compinit; else compinit -C; fi
}
compdef _atac atac-az

# fzf-tab: replace zsh menu selection with fzf (must load after compinit)
source /opt/homebrew/share/fzf-tab/fzf-tab.zsh

# fzf-tab config
zstyle ':fzf-tab:*' fzf-flags --height=40% --layout=reverse --border
zstyle ':fzf-tab:complete:fabric:*' fzf-preview 'echo {}'
zstyle ':fzf-tab:complete:*' switch-group '<' '>'   # switch groups with < / >



export NVM_DIR="$HOME/.nvm"
# Lazy-load nvm: sourcing it eagerly ran `nvm use default` on every shell (~2.9s)
# and still left `nvm current` == system (node comes from Homebrew). The first
# call to nvm loads the real nvm, then re-runs the command; node, npm and npx
# stay Homebrew's until then.
_load_nvm() {
  unfunction nvm 2>/dev/null
  [ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
  [ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"
}
nvm() { _load_nvm; nvm "$@"; }
ssh-add --apple-load-keychain -q 2>/dev/null

# ===== Widget-wrapping plugins: keep these last =====
# fzf-tab must come before them, and zsh-syntax-highlighting must be sourced
# after every other widget is defined.
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
