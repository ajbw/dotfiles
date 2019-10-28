source /usr/local/share/antigen/antigen.zsh

# Uncomment the following line to use case-sensitive completion.
CASE_SENSITIVE="true"

# Uncomment the following line to display red dots whilst waiting for completion.
COMPLETION_WAITING_DOTS="true"

ZSH_DISABLE_COMPFIX="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# The optional three formats: "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
HIST_STAMPS="yyyy-mm-dd"

antigen use oh-my-zsh

antigen bundle git
antigen bundle brew
antigen bundle bundler
antigen bundle vi-mode
antigen bundle wd
antigen bundle rbenv

antigen bundle mafredri/zsh-async
antigen bundle sindresorhus/pure

antigen bundle zdharma/fast-syntax-highlighting
antigen bundle zsh-users/zsh-autosuggestions

zstyle :prompt:pure:path color 027

antigen apply

# User configuration

alias ls="ls -G --color=always"

export PATH="/usr/bin:/bin:/usr/sbin:/sbin:/usr/local/bin:/opt/X11/bin:/usr/local/ncbi/blast/bin:/usr/texbin"
# export MANPATH="/usr/local/man:$MANPATH"
export PATH="/usr/local/bin:/usr/local/opt/gnu-sed/libexec/gnubin:/usr/local/opt/coreutils/libexec/gnubin:$PATH:$HOME/bin"

export PINENTRY_USER_DATA=$TTY
#eval $(perl -I${HOME}/perl5/lib/perl5 -Mlocal::lib)

GPG_TTY=$(tty)
export GPG_TTY

export PATH="$PATH:$HOME/.rbenv/bin"
if which rbenv > /dev/null; then eval "$(rbenv init -)"; fi

PATH="/Users/aspillane/.perl5/bin${PATH+:}${PATH}"; export PATH;
PERL5LIB="/Users/aspillane/.perl5/lib/perl5${PERL5LIB+:}${PERL5LIB}"; export PERL5LIB;
PERL_LOCAL_LIB_ROOT="/Users/aspillane/.perl5${PERL_LOCAL_LIB_ROOT+:}${PERL_LOCAL_LIB_ROOT}"; export PERL_LOCAL_LIB_ROOT;
PERL_MB_OPT="--install_base \"/Users/aspillane/.perl5\""; export PERL_MB_OPT;
PERL_MM_OPT="INSTALL_BASE=/Users/aspillane/.perl5"; export PERL_MM_OPT;
export PATH="/usr/local/opt/curl/bin:$PATH"

if [ -x "/usr/local/opt/nvm/nvm.sh" ]; then
  export NVM_DIR="$HOME/.nvm"
  . "/usr/local/opt/nvm/nvm.sh"
fi

[ -f ~/.fzf.colors ] && source ~/.fzf.colors

export RIPGREP_CONFIG_PATH="$HOME/.ripgreprc"

export MANPAGER='col -bx | vim -c ":set ft=man nonu nolist" -R -'
export PATH="/usr/local/opt/mysql-client/bin:$PATH"
