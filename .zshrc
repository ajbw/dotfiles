#!/bin/zsh

umask u=rwx,g=rwx

case "$(uname)" in
	Darwin)
		LS_OPTIONS=("-G" "-F" "-b" "-T")
		;;
	*)
		eval `dircolors ~/.dir_colors`
		LS_OPTIONS=($LS_OPTIONS "--color=auto" "-F" "-b" "-T" "0")
		;;
esac

alias ls="/bin/ls $LS_OPTIONS"

alias mutt="/usr/bin/mutt -F ~/.mutt/muttrc-gmail"
alias mutts="/usr/bin/mutt -F ~/.mutt/muttrc-synarch"
alias muttw="/usr/bin/mutt -F ~/.mutt/muttrc-wotif"
alias muttq="/usr/bin/mutt -F ~/.mutt/muttrc-qut"

case "$(uname)" in
	Darwin)
		alias tmux="TERM=xterm-256color /opt/local/bin/tmux"
		;;
	*)
		alias tmux="TERM=xterm-256color /usr/bin/tmux"
		;;
esac

alias git-cleanup='if git branch -l --merged | grep -qv "^*"; then git branch -d $(git branch -l --merged | grep -v "^*"); fi; git remote prune origin'

# Completion

zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
autoload -U compinit; compinit

# Initialize colors.
autoload -U colors
colors

# Allow for functions in the prompt.
setopt PROMPT_SUBST

# Autoload zsh functions.
fpath=(~/.zsh/functions $fpath)
autoload -U ~/.zsh/functions/*(:t)

# Enable auto-execution of functions.
typeset -ga preexec_functions
typeset -ga precmd_functions
typeset -ga chpwd_functions

# Append git functions needed for prompt.
preexec_functions+='preexec_update_git_vars'
precmd_functions+='precmd_update_git_vars'
chpwd_functions+='chpwd_update_git_vars'

if [ -x /etc/profile.d/prompt.sh ]; then
    . /etc/profile.d/prompt.sh # get nice prompts even when it's not a login shell
else
    PS1='$ '
    PS2='> '
    case "$SHELL" in
      /bin/pdksh)
        PS1='! $ '
      ;;
      /bin/ksh)
        PS1='! ${PWD/#$HOME/~}$ '
      ;;
      /bin/zsh|/usr/local/bin/zsh)
        PS1=$'%{$reset_color%}%n@%m:%~$(prompt_have_krb5_ticket)$(prompt_git_info)$(prompt_background_jobs) %{%(!.$fg_no_bold[red].$fg_no_bold[green])%}%#> %(?..$(prompt_last_exit_status))%{$reset_color%}'
        case "$TERM" in
          screen*)
            #PS1="%{k%n:%(3~|%-1~/.../%1~|%~)\\%}$PS1"
            ;;
          rxvt*|xterm*)
            PS1="%{]0;%n@%m:%~%}$PS1"
            ;;
        esac
        PS2="%_> "
      ;;
      /bin/ash)
        PS1='$ '
      ;;
      *)
        case "`id -u`" in
          0)
            colour="0;31m"
            ;;
          *)
            colour="0;32m"
            ;;
        esac
        case "$TERM" in
          rxvt*|xterm*)
            PS1="\[\e]0;\u@\h:\w\a\[\e[0m\]\u@\h:\w \[\e[$colour\]\\$> \[\e[0m\]"
            ;;
          screen*)
            PS1="\[\ek\u:\W\e\\\\\]\[\e[0m\]\u@\h:\w \[\e[$colour\]\\$> \[\e[0m\]"
            ;;
          *)
            PS1="\[\e[0m\]\u@\h:\w \[\e[$colour\]\\$> \[\e[0m\]"
            ;;
        esac
        unset colour
      ;;
    esac
    export PS1 PS2
fi

# Key bindings

bindkey -v

bindkey -a j        vi-down-line-or-history \
                  vi-down-line-or-history \
           "[6~"  vi-down-line-or-history
bindkey -v        vi-down-line-or-history \
           "[6~"  vi-down-line-or-history

bindkey -a k        vi-up-line-or-history \
                  vi-up-line-or-history \
           "[5~"  vi-up-line-or-history
bindkey -v        vi-up-line-or-history \
           "[5~"  vi-up-line-or-history

bindkey -v        backward-delete-char
bindkey -v        backward-delete-char

bindkey -a "[3~"  vi-delete-char
bindkey -v "[3~"  vi-delete-char

bindkey -a "[1~"  vi-beginning-of-line
bindkey -v "[1~"  vi-beginning-of-line

bindkey -a "[4~"  vi-end-of-line
bindkey -v "[4~"  vi-end-of-line

bindkey -a "[2~"  vi-insert
bindkey -v "[2~"  overwrite-mode

bindkey -a u        undo
bindkey -a U        redo

bindkey -a        history-incremental-search-backward
bindkey -v        history-incremental-search-backward

bindkey -a /        history-incremental-search-backward

alias asdf="echo 'Switching to Dvorak layout; type aoeu to revert to Qwerty'; xmodmap ~/.xmodmap/dvorak"
alias aoeu="echo 'Switching to Qwerty layout; type asdf to revert to Dvorak'; xmodmap ~/.xmodmap/qwerty"
