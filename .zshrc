# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

test -f /usr/local/share/antigen/antigen.zsh && source /usr/local/share/antigen/antigen.zsh
test -f /opt/homebrew/share/antigen/antigen.zsh && source /opt/homebrew/share/antigen/antigen.zsh

# Uncomment the following line to use case-sensitive completion.
CASE_SENSITIVE="true"

# Uncomment the following line to display red dots whilst waiting for completion.
COMPLETION_WAITING_DOTS="true"

ZSH_DISABLE_COMPFIX="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# The optional three formats: "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
HIST_STAMPS="yyyy-mm-dd"
HISTSIZE=1000000000

antigen use oh-my-zsh

antigen bundle git
antigen bundle brew
antigen bundle bundler
antigen bundle vi-mode
antigen bundle wd
antigen bundle rbenv

antigen bundle mafredri/zsh-async@main

antigen theme romkatv/powerlevel10k

antigen bundle zdharma-continuum/fast-syntax-highlighting
antigen bundle zsh-users/zsh-autosuggestions

antigen apply

# User configuration

alias ls="ls -G --color=always"

alias ewetest="aws_key_gen login -p ewetest -r arn:aws:iam::408096535527:role/EWETEST_ReadOnly"
alias eweprodp="aws_key_gen login -a EXPESO -p eweprodp -r arn:aws:iam::308506315341:role/EWEAWS_ReadOnly"
alias cat-sandbox="aws_key_gen login -p cat-sandbox -r arn:aws:iam::937035319337:role/ReadOnly"
alias nimbus-test="aws_key_gen login -p nimbus-test -r arn:aws:iam::085881308644:role/User"
alias nimbus-prod="aws_key_gen login -a DECAF -p nimbus-prod -r arn:aws:iam::681113838903:role/User"
alias nimbus-prodp="aws_key_gen login -a EXPESO -p nimbus-prodp -r arn:aws:iam::244559034330:role/User"
alias lodgingpartner-test="aws_key_gen login -p lodgingpartner-test -r arn:aws:iam::829706961041:role/ReadOnly"
alias lodgingpartner-prod="aws_key_gen login -a DECAF -p lodgingpartner-prod -r arn:aws:iam::597452752987:role/ReadOnly"
alias connectedtrips-test="aws_key_gen login -p connectedtrips-test -r arn:aws:iam::042074587677:role/ReadOnly"
alias connectedtrips-prod="aws_key_gen login -a DECAF -p connectedtrips-prod -r arn:aws:iam::852182478929:role/ReadOnly"
alias hiflexpoc="aws_key_gen login -p hiflexpoc -r arn:aws:iam::815294430419:role/ReadOnly"

alias rr="rbenv rehash"

alias grbom="git rebase origin/master"
alias grboma="git rebase origin/main"
alias 'gpu!'='git push -u origin $(current_branch) -f'
alias 'gpu!!'='git push -u origin $(current_branch) -f --delete'
alias gpr="hub pull-request"
alias gce='git commit --allow-empty'
alias gcma='git checkout main'
alias gdb='git branch -d'
alias 'gdb!'='git branch -D'
alias gcob='git checkout -b'
alias gmt='git mergetool'

alias k="kubectl"
alias s="saml2aws login -a sea"
alias d="saml2aws login -a decaf"
alias e="saml2aws login -a expeso"
alias eks="aws eks --region us-west-2 update-kubeconfig --name kmc-default --alias kmc-default"

function id2ip () {
  REGION=$2
  if [ "${REGION}" = "" ]; then
    REGION=us-west-2
  fi
  aws --region "${REGION}" ec2 describe-instances --instance-ids "${1}" \
    | jq '.Reservations[].Instances[].NetworkInterfaces[].PrivateIpAddress'
}

alias gcl='if git branch -l --merged | grep -qv "^*"; then git branch -d $(git branch -l --merged | grep -v "^*"); fi; git remote prune origin'
alias gpu='git push -u origin $(current_branch)'
alias gsps='git --no-pager show --pretty=short --show-signature'

function ymovewin() {
  _window=$1
  _space=$2
  yabai -m query --windows | jq -r ".[] | select(.app == \"${_window}\") | .id" | xargs -R 1 -I ID yabai -m window ID --space ${_space}
}

function ymovespace() {
  _space=$1
  _display=$2
  yabai -m space "${_space}" --display "${_display}"
}

function yshowspace() {
  _label=$1
  yabai -m query --spaces | jq ".[] | select(.label == \"${_label}\")"
}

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

[ -f ~/.fzf.colors ] && source ~/.fzf.colors

export RIPGREP_CONFIG_PATH="$HOME/.ripgreprc"

export MANPAGER="/bin/sh -c \"col -b | vim -c 'runtime ftplugin/man.vim | set ft=man ro nomod nolist iskeyword+=:' -\""
export PATH="/usr/local/opt/mysql-client/bin:$PATH"

if [ -f ~/.zshrc-local ]; then
  source ~/.zshrc-local
fi

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

eval "$(/opt/homebrew/bin/brew shellenv)"
eval "$(zoxide init zsh)"
eval "$(/usr/libexec/path_helper)"

export PATH="${PATH}:${HOME}/.krew/bin"

export EDITOR=/usr/bin/vim

__git_files () { 
    _wanted files expl 'local files' _files     
}
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
export PATH="/opt/homebrew/opt/teleport@11.3/bin:$PATH"
