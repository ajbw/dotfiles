# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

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

antidote load

# User configuration

alias ls="ls -G --color=always"

alias rr="rbenv rehash"

alias grbom="git rebase origin/master"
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

export PATH="/usr/bin:/bin:/usr/sbin:/sbin:/usr/local/bin:/opt/X11/bin:/usr/local/ncbi/blast/bin:/usr/texbin"
# export MANPATH="/usr/local/man:$MANPATH"
export PATH="/usr/local/bin:/usr/local/opt/gnu-sed/libexec/gnubin:/usr/local/opt/coreutils/libexec/gnubin:$PATH:$HOME/bin"

export PINENTRY_USER_DATA=$TTY
#eval $(perl -I${HOME}/perl5/lib/perl5 -Mlocal::lib)

GPG_TTY=$(tty)
export GPG_TTY

export PATH="$HOME/.rbenv/shims:$PATH"
if which rbenv > /dev/null; then eval "$(rbenv init -)"; fi

PATH="/Users/aspillane/.perl5/bin${PATH+:}${PATH}"; export PATH;
PERL5LIB="/Users/aspillane/.perl5/lib/perl5${PERL5LIB+:}${PERL5LIB}"; export PERL5LIB;
PERL_LOCAL_LIB_ROOT="/Users/aspillane/.perl5${PERL_LOCAL_LIB_ROOT+:}${PERL_LOCAL_LIB_ROOT}"; export PERL_LOCAL_LIB_ROOT;
PERL_MB_OPT="--install_base \"/Users/aspillane/.perl5\""; export PERL_MB_OPT;
PERL_MM_OPT="INSTALL_BASE=/Users/aspillane/.perl5"; export PERL_MM_OPT;
export PATH="/usr/local/opt/curl/bin:$PATH"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"  # This loads nvm
[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"  # This loads nvm bash_completion
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

autoload -U add-zsh-hook

load-nvmrc() {
  local nvmrc_path
  nvmrc_path="$(nvm_find_nvmrc)"

  if [ -n "$nvmrc_path" ]; then
    local nvmrc_node_version
    nvmrc_node_version=$(nvm version "$(cat "${nvmrc_path}")")

    if [ "$nvmrc_node_version" = "N/A" ]; then
      nvm install
    elif [ "$nvmrc_node_version" != "$(nvm version)" ]; then
      nvm use
    fi
  elif [ -n "$(PWD=$OLDPWD nvm_find_nvmrc)" ] && [ "$(nvm version)" != "$(nvm version default)" ]; then
    echo "Reverting to nvm default version"
    nvm use default
  fi
}

add-zsh-hook chpwd load-nvmrc
load-nvmrc

export RIPGREP_CONFIG_PATH="$HOME/.ripgreprc"

export MANPAGER="/bin/sh -c \"col -b | vim -c 'runtime ftplugin/man.vim | set ft=man ro nomod nolist iskeyword+=:' -\""
export PATH="/usr/local/opt/mysql-client/bin:$PATH"

if [ -f ~/.zshrc-local ]; then
  source ~/.zshrc-local
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

eval "$(/opt/homebrew/bin/brew shellenv)"
eval "$(zoxide init zsh)"
eval "$(/usr/libexec/path_helper)"

export PATH="${PATH}:${HOME}/.krew/bin"

export EDITOR=/opt/homebrew/bin/vim

# __git_files () { 
#     _wanted files expl 'local files' _files     
# }
export PATH="/opt/homebrew/bin:$PATH"

ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT

function zvm_after_init() {
  eval "$(fzf --zsh)"
}
[ -f ~/.fzf.colors ] && source ~/.fzf.colors
export FZF_DEFAULT_COMMAND='rg --files --hidden'

alias staging="AWS_REGION=ap-southeast-2 aws-vault exec montu-staging"
alias prod="AWS_REGION=ap-southeast-2 aws-vault exec montu-prod"
alias playground="AWS_REGION=ap-southeast-2 aws-vault exec montu-playground"

# export VOLTA_HOME="$HOME/.volta"
# export PATH="$VOLTA_HOME/bin:$PATH"
export NODE_OPTIONS='--max_old_space_size=12288'
export PATH="/opt/homebrew/opt/mysql-client/bin:$PATH"
export PATH="/opt/homebrew/opt/mysql-client@8.4/bin:$PATH"

export RIPGREP_CONFIG_PATH=~/.rgrc
