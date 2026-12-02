case "$(uname)" in
  Darwin)
    # macOS specific config
    source ~/.zshrc-macos
    ;;
  Linux)
    # Linux-specific config
    source ~/.zshrc-linux
    ;;
  *)
    echo "Unknown OS, no spesific configuration for: $(uname)"
    ;;
esac

if command -v nvim >/dev/null 2>&1; then
  export MANPAGER="nvim +Man!"
fi

source ${HOME}/.env

# Async for zsh, used by pure
zplug "mafredri/zsh-async", from:github
zplug 'sindresorhus/pure', use:pure.zsh, from:github, as:theme

# oh-my-zsh
zplug 'plugins/git', from:oh-my-zsh
zplug 'plugins/github', from:oh-my-zsh
zplug 'plugins/extract', from:oh-my-zsh
zplug 'plugins/vi-mode', from:oh-my-zsh
zplug 'plugins/pass', from:oh-my-zsh
zplug 'plugins/colored-man-pages', from:oh-my-zsh
zplug "lib/completion", from:oh-my-zsh
zplug "lib/theme-and-appearance", from:oh-my-zsh

# zsh-users
zplug "zsh-users/zsh-syntax-highlighting", defer:2
zplug "zsh-users/zsh-completions"
zplug "zsh-users/zsh-history-substring-search", defer:3

zplug "MichaelAquilina/zsh-you-should-use"

zplug load

# Install plugins if there are plugins that have not been installed
if ! zplug check --verbose; then
    printf "Install zplug plugins? [y/N]: "
    if read -q; then
        echo; zplug install
    fi
fi

source <(fzf --zsh)

if command -v fd > /dev/null; then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi

# Misc
if command -v trash-put >/dev/null 2>&1; then
  alias rm='trash-put'
fi
alias o='ls -latr'
alias ns='nvim ~/notes/scratchpad.md'

# Open the newest file in ~/Downloads using vifm's filetype/filextype rules
op() {
  local f=( ~/Downloads/*(N.om[1]) )
  (( $#f )) || { echo "op: no files in ~/Downloads" >&2; return 1 }
  if command -v vifm >/dev/null 2>&1; then
    vifm --select "$f[1]" +'normal! l' +'quit'
  elif [[ "$(uname)" == Darwin ]]; then
    open "$f[1]"
  else
    xdg-open "$f[1]" >/dev/null 2>&1 &!
  fi
}

# Keyboard
alias setkb='setxkbmap -option caps:escape -layout fiWithProgrammer -variant programmer'

alias ppminit='ppm docker down && ppm docker up && ppm dev docker init'

# Dictionary
alias enfi='trans en:fi '
alias fien='trans fi:en '

# Subtitles
alias suben='subliminal download -s -l en '
alias subfi='subliminal download -s -l fi '

# Torrent
alias torrent='transmission-daemon; stig'

# Directory
alias cdd='cd ~/Downloads/'
alias cddt='cd ~/Downloads/transmission'
alias cdc='cd ~/Documents/'
alias cdr='cd ~/dotfiles/root/'
alias cdrc='cd ~/dotfiles/root/.config/'
alias cdp='cd ~/Projects/'
alias cdpl='cd ~/Projects/louhi/'
alias cdps='cd ~/Projects/saashop/'
alias cdpp='cd ~/Projects/personal/'

export EDITOR='nvim'
# Skip nvim's startup terminal queries (bg colour detection); terminal is always dark
export NVIM_NOTTYFAST=1
export BROWSER='qutebrowser'

# bindkey -M vicmd '/' fzf-history-widget
# bindkey '^j' vi-forward-word

# Lines configured by zsh-newuser-install
HISTFILE=~/.histfile
HISTSIZE=3000
SAVEHIST=3000

export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init -)"

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$HOME/.cargo/bin:$PATH"
