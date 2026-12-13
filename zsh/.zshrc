autoload -Uz compinit
compinit

zstyle ':completion:*' menu select

if type brew &>/dev/null; then
  source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh
fi

# replace ls with eza
# source: https://github.com/garuda-linux/pkgbuilds/blob/main/garuda-fish-config/config.fish 
alias ls='eza -al --group-directories-first'
alias lsz='eza -al --total-size --group-directories-first'
alias la='eza -a --group-directories-first'
alias ll='eza -l --group-directories-first'
alias lt='eza -aT --group-directories-first'
alias l.='eza -ald --group-directories-first .*'

setopt autocd

#alias ..='cd ..'
#alias ...='cd ../..'
#alias ....='cd ../../..'
#alias .....='cd ../../../..'
#alias ......='cd ../../../../..'

alias reload='source ~/.zshrc'

# Reload zshrc file to apply changes.
# This means no need to restart terminal to check changes.
alias reload='source ~/.zshrc'

export PATH=$PATH:~/zig-x86_64-macos-0.17.1

. "$HOME/.local/bin/env"

# Unity CLI
. "/Users/john/.unity/env"