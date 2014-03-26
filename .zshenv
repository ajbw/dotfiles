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
HISTSIZE=5000; SAVEHIST=$HISTSIZE

if [ "`id -u`" -eq 0 ]; then
  export PATH="$PATH:/sbin:/usr/sbin:/usr/local/sbin:/opt/sbin"
fi
export PATH="/opt/bin:/opt/local/bin:$PATH:$HOME/bin"

export EC2_HOME=~/Downloads/ec2-api-tools-1.5.2.4
export EC2_PRIVATE_KEY=~/.ec2/pk-DSCVY2MBFREH7E6FC5LM2SQTBVZ4HX4N.pem
export EC2_CERT=~/.ec2/cert-DSCVY2MBFREH7E6FC5LM2SQTBVZ4HX4N.pem
export EC2_URL=https://ec2.us-west-1.amazonaws.com
export PATH=$PATH:~/Downloads/ec2-api-tools-1.5.2.4/bin
export JAVA_HOME=/Library/Java/Home
export CLASSPATH="$HOME/lib/*"

export DOCKER_HOST=tcp://127.0.0.1:4243

if which virtualenvwrapper.sh-2.7 &>/dev/null; then
    export WORKON_HOME=$HOME/.virtualenvs
    source `which virtualenvwrapper.sh-2.7`
fi
