test -f /opt/homebrew/opt/antidote/share/antidote/antidote.zsh && source /opt/homebrew/opt/antidote/share/antidote/antidote.zsh

# Uncomment the following line to use case-sensitive completion.
CASE_SENSITIVE="true"

# Uncomment the following line to display red dots whilst waiting for completion.
COMPLETION_WAITING_DOTS="true"

ZSH_DISABLE_COMPFIX="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# The optional three formats: "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
HIST_STAMPS="yyyy-mm-dd"
HISTSIZE=999999999
SAVEHIST=999999999
HISTFILESIZE=100000000
setopt hist_ignore_all_dups
setopt hist_ignore_space
setopt -o sharehistory

# zsh-nvm plugin settings
export NVM_COMPLETION=true NVM_AUTO_USE=true NVM_LAZY_LOAD=true

antidote load

# User configuration

alias ls="ls -G --color=always"

alias rr="rbenv rehash"

alias gd="git diff"
alias ga="git add"
alias gc="git commit --verbose"
alias gco="git checkout"
alias gpl="git pull"
alias grbom="git rebase origin/main"
alias grboma="git rebase origin/main"
alias grbc='git rebase --continue'
alias grba='git rebase --abort'
alias 'gpu!'='git push -u origin $(git branch --show-current) -f'
alias 'gpu!!'='git push -u origin $(git branch --show-current) -f --delete'
alias gpr="hub pull-request"
alias gce='git commit --allow-empty'
alias gcma='git checkout main'
alias gcst='git checkout staging'
alias gdb='git branch -d'
alias 'gdb!'='git branch -D'
alias gcob='git checkout -b'
alias gmt='git mergetool'
alias gst='git status'
alias 'gc!'='git commit --amend --verbose'
alias 'gcane'='git commit --amend --verbose --no-edit'
alias gwip='git add -A; git rm $(git ls-files --deleted) 2> /dev/null; git commit --no-verify --no-gpg-sign -m "--wip-- [skip ci]"'
alias gunwip='git log -n 1 | grep -q -c "\-\-wip\-\-" && git reset HEAD~1'
alias gcd=cd $(git rev-parse --show-toplevel)
alias gfa='git fetch --all'
alias gblr='git branch --sort=-committerdate | head -10'

alias pru='gh pr view --json url | jq -r .url | pbcopy'
alias prd='gh pr create -e -d'
alias prdt='gh pr create -e -d -l "DO NOT MERGE"'
alias prv='gh pr view --web'
alias prr='gh pr ready'
alias prm='gh pr merge'

function id2ip () {
  REGION=$2
  if [ "${REGION}" = "" ]; then
    REGION=us-west-2
  fi
  aws --region "${REGION}" ec2 describe-instances --instance-ids "${1}" \
    | jq '.Reservations[].Instances[].NetworkInterfaces[].PrivateIpAddress'
}

alias gcl='git for-each-ref --format "%(refname:short) %(upstream:track) %(HEAD)" | fgrep -v "*" | fgrep "[gone]" | cut -f1 -d" " | xargs git branch -D; git remote prune origin'
alias gpu='git push -u origin $(git branch --show-current)'
alias gsps='git --no-pager show --pretty=short --show-signature'

alias n=nvim

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

export PATH="$HOME/bin:/opt/homebrew/opt/mysql-client/bin:/opt/homebrew/opt/mysql-client@8.4/bin:$PATH"
export PATH="$HOME/.rbenv/shims:$PATH"
export PATH="${PATH}:${HOME}/.krew/bin"

export PINENTRY_USER_DATA=$TTY

GPG_TTY=$(tty)
export GPG_TTY

if which rbenv > /dev/null; then eval "$(rbenv init -)"; fi

autoload -U add-zsh-hook

export RIPGREP_CONFIG_PATH="$HOME/.ripgreprc"

if [ -f ~/.zshrc-local ]; then
  source ~/.zshrc-local
fi

#eval "$(/opt/homebrew/bin/brew shellenv)"
eval "$(zoxide init zsh)"
eval "$(/usr/libexec/path_helper)"

export EDITOR=nvr
if [ -z "${NVIM}" ]; then
  alias nvim="nvr --servername ${PWD}/.nvim.sock.$$"
  export MANPAGER="nvim '+Man!'"
else
  alias nvim="nvr -s --servername ${NVIM}"
  export MANPAGER="nvr -s --remote --servername ${NVIM} -c Man! -O -"
fi

ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT

function zvm_after_init() {
  eval "$(fzf --zsh)"
}

[ -f ~/.fzf.colors ] && source ~/.fzf.colors
export FZF_DEFAULT_COMMAND='rg --files --hidden'

export NODE_OPTIONS='--max_old_space_size=12288'

export RIPGREP_CONFIG_PATH=~/.rgrc
export NX_TUI=false

function setcdpath() {
  _git_top_level=$(git rev-parse --show-toplevel || echo -n '')
  if [ -n "${_git_top_level}" ]; then
    export CDPATH=".:${_git_top_level}"
  else
    export CDPATH="."
  fi
}
add-zsh-hook chpwd setcdpath
