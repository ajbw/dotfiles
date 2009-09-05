#!/bin/zsh
# ZSH Options

  setopt append_history
  setopt auto_list
  setopt auto_menu
unsetopt beep
  setopt complete_in_word
  setopt hist_ignore_all_dups
  setopt hist_reduce_blanks
  setopt interactive_comments
unsetopt multios

# Temp directory

export TMPDIR=~/tmp; TMPPREFIX=$TMPDIR/zsh

# Editor

export EDITOR=vim;   VISUAL=$EDITOR

# History

HISTFILE=~/.zhistory
HISTSIZE=500; SAVEHIST=$HISTSIZE

if [ "`id -u`" -eq 0 ]; then
  export PATH="$PATH:/sbin:/usr/sbin:/usr/local/sbin:/opt/sbin"
fi
export PATH="$PATH:$HOME/bin:/opt/bin"
