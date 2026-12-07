for keymap in 'emacs' 'viins' 'vicmd'; do
  # Home variations (Kitty native, App Cursor, Tmux, xterm)
  bindkey -M $keymap '\e[H'  beginning-of-line 2>/dev/null
  bindkey -M $keymap '\eOH'  beginning-of-line 2>/dev/null
  bindkey -M $keymap '\e[1~' beginning-of-line 2>/dev/null
  bindkey -M $keymap '\e[7~' beginning-of-line 2>/dev/null
  bindkey -M $keymap '\eOw'  beginning-of-line 2>/dev/null

  # End variations
  bindkey -M $keymap '\e[F'  end-of-line 2>/dev/null
  bindkey -M $keymap '\eOF'  end-of-line 2>/dev/null
  bindkey -M $keymap '\e[4~' end-of-line 2>/dev/null
  bindkey -M $keymap '\e[8~' end-of-line 2>/dev/null
  bindkey -M $keymap '\eOq'  end-of-line 2>/dev/null

  # Delete key
  bindkey -M $keymap '\e[3~' delete-char 2>/dev/null
done


# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Lines configured by zsh-newuser-install
HISTFILE=~/.histfile
HISTSIZE=1000
SAVEHIST=1000
setopt autocd extendedglob notify appendhistory
bindkey -v
# End of lines configured by zsh-newuser-install

if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
  bindkey -M viins '^R' fzf-history-widget
  bindkey -M vicmd '^R' fzf-history-widget
fi

# The following lines were added by compinstall
zstyle :compinstall filename '/home/deodato/.zshrc'

autoload -Uz compinit
compinit
# End of lines added by compinstall
#
export PATH=$PATH:~/.local/bin
export PATH="$HOME/.local/bin:$HOME/.fzf/bin:$PATH"
export VISUAL="nvim"
export EDITOR="nvim"
export PATH=$PATH:/var/lib/gems/3.2.0/bin/
export PATH=/home/deodato/.opencode/bin:$PATH

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
source ~/powerlevel10k/powerlevel10k.zsh-theme
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

if command -v lsd &> /dev/null; then
    alias ls='lsd'
    alias ll='lsd -l'
    alias la='lsd -a'
    alias lla='lsd -la'
fi
if command -v bat &> /dev/null; then
    alias cat='bat'
    alias less='bat'
fi
alias kssh="kitten ssh"
alias kdiff="kitten diff"
alias icat="kitten icat"
alias upkitty="curl -L https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin"

alias connect-vpn="gp-saml-gui -S --clientos=Linux --allow-insecure-crypto --gateway connexion.ina.fr -- --background"
alias disconnect-vpn="sudo killall openconnect"

alias run-media="docker compose -f ~/docker-compose.yml up -d"
alias stop-media="docker compose -f ~/docker-compose.yml down"

alias air="ai-memory run"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

play-video() {
    mpv --profile=sw-fast --vo=kitty --vo-kitty-use-shm=yes --really-quiet "$*"
}

_uv_sync_project_env() {
  local dir="$PWD"
  while [[ "$dir" != "/" ]]; do
    if [[ -f "$dir/.python-version" ]]; then
      local name="$(<"$dir/.python-version")"
      local candidate="$HOME/.venvs/$name"
      if [[ -f "$candidate/bin/activate" ]]; then
        export UV_PROJECT_ENVIRONMENT="$candidate"
        export UV_PYTHON="$candidate/bin/python"
        if [[ "${VIRTUAL_ENV:-}" != "$candidate" ]]; then
          [[ -n "${_UV_AUTO_VENV:-}" ]] && typeset -f deactivate >/dev/null && deactivate
          VIRTUAL_ENV_DISABLE_PROMPT=1 source "$candidate/bin/activate"
          _UV_AUTO_VENV="$candidate"
        fi
        return
      fi
      break
    fi
    dir="${dir:h}"
  done
  unset UV_PROJECT_ENVIRONMENT UV_PYTHON
  if [[ -n "${_UV_AUTO_VENV:-}" && "${VIRTUAL_ENV:-}" == "$_UV_AUTO_VENV" ]]; then
    typeset -f deactivate >/dev/null && deactivate
  fi
  unset _UV_AUTO_VENV
}
autoload -Uz add-zsh-hook
add-zsh-hook chpwd _uv_sync_project_env
_uv_sync_project_env
