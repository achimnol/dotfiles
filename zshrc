# Zsh configuration (starship prompt)

# --- Homebrew (before compinit so its completions are picked up) ---
%if _platform == "linux":
test -d ~/.linuxbrew && eval "$(~/.linuxbrew/bin/brew shellenv)"
test -d /home/linuxbrew/.linuxbrew && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
%end

# --- Completion ---
# -u: trust fpath dirs owned by other users (e.g., a shared linuxbrew install)
autoload -Uz compinit
compinit -u
zstyle ':completion:*' menu select

# --- History ---
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt append_history
setopt hist_ignore_dups
setopt hist_ignore_space
setopt no_share_history

# --- Key bindings ---
# Use emacs keymap (Ctrl+R for reverse search, etc.)
# oh-my-zsh set this implicitly; needed now that we use starship directly.
bindkey -e

# --- Options ---
unsetopt auto_cd

# --- Hooks and version managers ---
[ -d "$HOME/.local/bin" ] && export PATH="$HOME/.local/bin:$PATH"
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"
%if _platform == "linux":
# Use the systemd user ssh-agent (fixed socket) so that mosh/tmux sessions
# never see a stale forwarded agent socket.
_ssh_agent_sock="${XDG_RUNTIME_DIR:-/run/user/$UID}/ssh-agent.socket"
[ -S "$_ssh_agent_sock" ] && export SSH_AUTH_SOCK="$_ssh_agent_sock"
unset _ssh_agent_sock
%end
[ -f "$(which direnv)" ] && eval "$(direnv hook zsh)"
export NVM_DIR="$([ -z "${XDG_CONFIG_HOME-}" ] && printf %s "${HOME}/.nvm" || printf %s "${XDG_CONFIG_HOME}/nvm")"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
[ -s "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
export PYENV_ROOT="$HOME/.pyenv"
[ -d $PYENV_ROOT/bin ] && export PATH="$PYENV_ROOT/bin:$PATH"
[ -d $PYENV_ROOT/bin ] && eval "$(pyenv init - zsh)"
command -v gvm >/dev/null && eval "$(gvm 1.26.4)"
export GOPATH="$HOME/go"
[ -d "$GOPATH/bin" ] && export PATH="$GOPATH/bin:$PATH"
[ -d "$REX_BIN_DIR" ] && export PATH="$REX_BIN_DIR:$PATH"

# --- Local config ---
if [ -f ~/.zshrc_local ]; then
  source ~/.zshrc_local
fi

# --- git clone via local cache (git-cclone) ---
# Opt-in: set GIT_CCLONE_WRAP=1 in ~/.zshrc_local to route `git clone` through
# `git cclone`. Unsupported options fall back to the plain `git clone`;
# use `command git clone ...` or `git clone --no-cache ...` to bypass.
if [[ -n "$GIT_CCLONE_WRAP" ]] && command -v git-cclone >/dev/null; then
  git() {
    if [[ "$1" == clone ]]; then shift; command git cclone "$@"; else command git "$@"; fi
  }
fi

# --- Git email cache (updated on cd, read by starship env_var) ---
_update_git_email() {
  if git rev-parse --is-inside-work-tree &>/dev/null; then
    export GIT_EMAIL=$(git config user.email)
  else
    unset GIT_EMAIL
  fi
}
_update_git_email  # initial shell
chpwd_functions+=(_update_git_email)

# --- pyenv extras ---
pyenv-install-sys() {
  # Ensure using system libraries only
  env PATH="$(tr ':' '\n' <<<"$PATH" | grep -v linuxbrew | paste -sd:)" \
      PYTHON_BUILD_SKIP_HOMEBREW=1 \
      pyenv install "$@"
}

# --- Starship prompt ---
eval "$(starship init zsh)"

# Prevent Ctrl+S from freezing terminal (which can be recovered with Ctrl+Q)
stty stop undef
stty start undef

# --- Aliases ---
alias ls='lsd'
alias dir='lsd'
alias ll='ls -l'
alias la='ls -A'
alias l='ls -CF'
alias tmux='tmux -2'
alias make='make -j'
alias sudo='sudo '  # let aliases work with sudo
alias serena='uvx --from git+https://github.com/oraios/serena serena'

alias rg='rg --colors path:fg:green --colors path:style:bold --colors match:bg:yellow --colors match:fg:black --colors match:style:nobold --context-separator=---- '

# Terminal key bindings (previously handled by oh-my-zsh)
bindkey '^[[H'  beginning-of-line      # Home (xterm)
bindkey '^[[F'  end-of-line            # End (xterm)
bindkey '^[[1~' beginning-of-line      # Home (tmux/screen)
bindkey '^[[4~' end-of-line            # End (tmux/screen)
bindkey '^[[3~' delete-char            # Delete
bindkey '^[[1;5C' forward-word         # Ctrl+Right
bindkey '^[[1;5D' backward-word        # Ctrl+Left
bindkey '^[[1;3C' forward-word         # Alt+Right
bindkey '^[[1;3D' backward-word        # Alt+Left
bindkey '^H'    backward-delete-word   # Ctrl+Backspace

# --- Environment ---
export TTY=$(tty)
export SVN_EDITOR=vim
export HGENCODING=UTF-8
export HGEDITOR=~/hgeditor
command -v nvim >/dev/null && export SUDO_EDITOR=nvim
export PAGER='less -RFX'
export GH_PAGER='less -RFX'
export CLAUDE_CODE_NO_FLICKER=1
export CLAUDE_CODE_TMUX_TRUECOLOR=true

typeset -U PATH

# vim: sts=2 sw=2 et
