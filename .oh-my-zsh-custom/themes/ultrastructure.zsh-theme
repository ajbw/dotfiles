## Plugin variables

# git plugin config
ZSH_THEME_GIT_PROMPT_PREFIX=" %{%F{red}%}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%{%b%f%} "
ZSH_THEME_GIT_PROMPT_DIRTY="%{%F{yellow}%}☂ " # Ⓓ
ZSH_THEME_GIT_PROMPT_UNTRACKED="%{%F{red}%}✚ " # ⓣ
#ZSH_THEME_GIT_PROMPT_CLEAN="%{%F{green}%}☀ " # Ⓞ
ZSH_THEME_GIT_PROMPT_ADDED="%{%F{green}%}✚ " # ⓐ ⑃
ZSH_THEME_GIT_PROMPT_MODIFIED="%{%F{yellow}%}✱ "  # ⓜ ⑁
ZSH_THEME_GIT_PROMPT_DELETED="%{%F{red}%}✖ " # ⓧ ⑂
ZSH_THEME_GIT_PROMPT_RENAMED="%{%F{blue}%}➜ " # ⓡ ⑄
ZSH_THEME_GIT_PROMPT_UNMERGED="%{%F{magenta}%}❕ " # ⓤ ⑊
ZSH_THEME_GIT_PROMPT_AHEAD="%{%F{blue}%}⬆ "
ZSH_THEME_GIT_PROMPT_BEHIND="%{%F{blue}%}⬇ "

# vi-mode plugin config
MODE_INDICATOR=" %{%F{red}%B%}✍ %{%b%f%}"
INS_MODE_INDICATOR=" %{%F{green}%B%}✍ %{%b%f%}"

## Local prompt variables

# Local time, color coded by last return code
_time_enabled="%(?.%{%F{242}%B%}.%{%F{red}%})%D{%H:%M:%S}%{%b%f%}"
_time_disabled="%{%F{242}%B%}%D{%H:%M:%S}%{%b%f%}"
_time=$_time_enabled

# User part, color coded by privileges
local _user="%(!.%{%F{red}%}.%{%F{green}%})%n"
# Hostname part.
local _host="%{%F{blue}%}%m"
# Compacted $PWD
local _pwd="%{%F{magenta}%}%3~"
# Backgrounded jobs - display when at least one job is running backgrounded
local _jobs="%(1j.%{%F{red}%B%}%j .)"
# Separators
local _black="%{%F{242}%B%}"
local _at="${_black}@"
local _colon="${_black}:"
local _end="${_black}╰─>%{%b%f%}"
local _start="${_black}╭─%{%b%f%}"

# Git info
function _us_git_part() {
    local _branch=$(current_branch)
    if [[ -n "$_branch" ]]; then
        echo "${_black}git${_colon}%{%F{blue}%B%}$_branch $(git_prompt_status)"
    fi
}

# Display exit code when the previous command exited with an error
_rc_enabled="%(?.. %{%F{red}%}%? ↵%{%b%f%})"
_rc_disabled=""
_rc=$_rc_enabled

# Current rbenv ruby version
function _ruby_version() {
    echo -n "${_black}ruby${_colon}%{%F{green}%B%}"
    rbenv local 2>/dev/null || rbenv global
}

# am I recording?
function _script_running() {
    local _pproc=$(ps -p $(ps -p $$ -o ppid=) -o comm=)
    if [ $_pproc = "script" ]; then
        echo -n "%{%F{red}%}RECORDING "
    fi
}

# JAVA_HOME set?
function _java_version() {
    echo -n "${_black}java${_colon}%{%F{yellow}%B%}"
    java -version 2>&1 | grep 'java version' | sed 's/^.*"\(.*\)".*$/\1/'
}

function accept-line-or-clear-warning () {
	if [[ -z $BUFFER ]]; then
		_time=$_time_disabled
		_rc=$_rc_disabled
	else
		_time=$_time_enabled
		_rc=$_rc_enabled
	fi
	zle accept-line
}
zle -N accept-line-or-clear-warning
bindkey '^M' accept-line-or-clear-warning

# AWS profile
function _aws_profile() {
  local _aws_profile_color="166"
  if ! aws_key_gen status &>/dev/null; then
    _aws_profile_color="red"
  fi
  echo -n "${_black}aws${_colon}%{%F{${_aws_profile_color}}%B%}${AWS_PROFILE:-default}"
}

## Prompts

PROMPT='${_start}${_time} ${_user}${_at}${_host}${_colon}${_pwd} $(_ruby_version) $(_java_version) $(_aws_profile) $(_us_git_part)${_jobs}$(_script_running)
${_end} '
RPS1='$(vi_mode_prompt_info)${_rc}'
