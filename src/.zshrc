ZDOTDIR="${ZDOTDIR:-$HOME}"
[ -d "${ZDOTDIR}" ] || mkdir -p "${ZDOTDIR}"

ANTIDOTE="${ZDOTDIR}/.antidote"
if [ ! -f "${ANTIDOTE}/antidote.zsh" ]; then
  git clone --depth=1 https://github.com/mattmc3/antidote.git ${ANTIDOTE}
fi
source "${ANTIDOTE}/antidote.zsh"
antidote load

PURE="${ZDOTDIR}/.pure"
if [ ! -d "${PURE}" ]; then
  git clone --depth=1 https://github.com/sindresorhus/pure.git ${PURE}
fi
fpath+=("${PURE}")

if type brew &>/dev/null; then
  fpath+=("$(brew --prefix)/share/zsh/site-functions")
fi

# ZSH core config

CASE_SENSITIVE="true" # use case-sensitive completion.
COMPLETION_WAITING_DOTS="true" # red dots while waiting
ZSH_DISABLE_COMPFIX="true"
ZVM_LINE_INIT_MODE=$ZVM_MODE_INSERT # vi mode

HIST_STAMPS="yyyy-mm-dd" # timestamps in history command output
HISTSIZE=999999999 # all the history
SAVEHIST=999999999 # all the history
HISTFILESIZE=100000000 # all the history
setopt hist_ignore_all_dups # dedupe history
setopt -o sharehistory # share history with all running instances

# Prompt configuration

autoload -U promptinit; promptinit

zstyle :prompt:pure:environment:node_version show yes
zstyle :prompt:pure:git:dirty detailed yes
zstyle :prompt:pure:environment:node_version symbol ''

prompt_pure_precustom() {
  psvar[22]=$AWS_PROFILE
}

prompt pure

# Aliases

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
alias gcd='cd $(git rev-parse --show-toplevel)'
alias gfa='git fetch --all'
alias gblr='git branch --sort=-committerdate | head -10'
alias gcl='git for-each-ref --format "%(refname:short) %(upstream:track) %(HEAD)" | fgrep -v "*" | fgrep "[gone]" | cut -f1 -d" " | xargs git branch -D; git remote prune origin'
alias gpu='git push -u origin $(git branch --show-current)'
alias gsps='git --no-pager show --pretty=short --show-signature'

alias pru='gh pr view --json url | jq -r .url | pbcopy'
alias prd='gh-pr-create -d'
alias prdt='gh-pr-create -d -l "DO NOT MERGE"'
alias pre='gh-pr-edit'
alias prv='gh pr view --web'
alias prr='gh pr ready'
alias prm='gh pr merge'

alias ls="ls -G --color=always"

function id2ip () {
  REGION=$2
  if [ "${REGION}" = "" ]; then
    REGION=us-west-2
  fi
  aws --region "${REGION}" ec2 describe-instances --instance-ids "${1}" \
    | jq '.Reservations[].Instances[].NetworkInterfaces[].PrivateIpAddress'
}

function dce () {
  kitten @ set-tab-color --self active_bg=#f7f0b8 inactive_bg=#a19b5a
  npx @devcontainers/cli exec "${@:-zsh}" --login
  kitten @ set-tab-color --self active_bg=NONE inactive_bg=NONE
}
alias dcu='npx @devcontainers/cli up --dotfiles-repository ajbw/dotfiles'

# Env vars

export FZF_DEFAULT_COMMAND='rg --files --hidden'
GPG_TTY=$(tty); export GPG_TTY
export NX_TUI=false
export NODE_OPTIONS='--max_old_space_size=12288'
export PATH="$HOME/bin:/opt/homebrew/opt/mysql-client/bin:/opt/homebrew/opt/mysql-client@8.4/bin:$PATH"
export PATH="$HOME/.rbenv/shims:$PATH"
export PATH="${PATH}:${HOME}/.krew/bin"
export PINENTRY_USER_DATA=$TTY
export RIPGREP_CONFIG_PATH="${HOME}/.rgrc"
export SANDBOX_SKIP_NVM=1

# Editor config: prefer nvr over nvim over vi

if type nvr &>/dev/null; then
  export EDITOR=nvr
  if [ -z "${NVIM}" ]; then
    alias nvim="nvr -s --servername ${PWD}/.nvim.sock.$$"
    export MANPAGER="nvim '+Man!'"
  else
    alias nvim="nvr --servername ${NVIM}"
    export MANPAGER="nvr --remote --servername ${NVIM} -c Man! -O -"
  fi
elif type nvim &>/dev/null; then
  export EDITOR=nvim
  export MANPAGER="nvim '+Man!'"
else
  export EDITOR=vi
fi

# Hooks

autoload -U add-zsh-hook

function zvm_after_init() {
  type zoxide >/dev/null && eval "$(zoxide init zsh)"
  [ -x /usr/libexec/path_helper ] && eval "$(/usr/libexec/path_helper)"
  type fzf >/dev/null && eval "$(fzf --zsh)"
  type fnm >/dev/null && eval "$(fnm env --use-on-cd --shell zsh)"
  [ -f ~/.fzf.colors ] && source ~/.fzf.colors
}

function chpwd_hook() {
  _git_top_level=$(git rev-parse --show-toplevel 2>/dev/null || echo -n '')
  # set CDPATH in git repos
  if [ -n "${_git_top_level}" ]; then
    export CDPATH=".:${_git_top_level}"
  else
    export CDPATH="."
  fi
}
add-zsh-hook chpwd chpwd_hook

# Local config

if [ -f ~/.zshrc-local ]; then
  source ~/.zshrc-local
fi
