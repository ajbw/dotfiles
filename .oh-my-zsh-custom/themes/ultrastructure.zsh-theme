## Plugin variables

# base16 plugin config
BASE16_SCHEME="bright"
BASE16_VARIANT="dark"

# git plugin config
ZSH_THEME_GIT_PROMPT_PREFIX=" %{$fg[red]%}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%{$reset_color%} "
ZSH_THEME_GIT_PROMPT_DIRTY="%{$fg[yellow]%}☂ " # Ⓓ
ZSH_THEME_GIT_PROMPT_UNTRACKED="%{$fg[red]%}✚ " # ⓣ
#ZSH_THEME_GIT_PROMPT_CLEAN="%{$fg[green]%}☀ " # Ⓞ
ZSH_THEME_GIT_PROMPT_ADDED="%{$fg[green]%}✚ " # ⓐ ⑃
ZSH_THEME_GIT_PROMPT_MODIFIED="%{$fg[yellow]%}✱ "  # ⓜ ⑁
ZSH_THEME_GIT_PROMPT_DELETED="%{$fg[red]%}✖ " # ⓧ ⑂
ZSH_THEME_GIT_PROMPT_RENAMED="%{$fg[blue]%}➜ " # ⓡ ⑄
ZSH_THEME_GIT_PROMPT_UNMERGED="%{$fg[magenta]%}❕ " # ⓤ ⑊
ZSH_THEME_GIT_PROMPT_AHEAD="%{$fg[blue]%}⬆ "
ZSH_THEME_GIT_PROMPT_BEHIND="%{$fg[blue]%}⬇ "

# krb5 plugin config
ZSH_THEME_KRB5_NO_TICKET=" %{$fg[red]%}⚠ %{$reset_color%}"

# vi-mode plugin config
MODE_INDICATOR=" %{$fg_bold[red]%}✍ %{$reset_color%}"
INS_MODE_INDICATOR=" %{$fg_bold[green]%}✍ %{$reset_color%}"

## Local prompt variables

# Local time, color coded by last return code
_time_enabled="%(?.%{$fg_bold[black]%}.%{$fg[red]%})%D{%H:%M:%S}%{$reset_color%}"
_time_disabled="%{$fg_bold[black]%}%D{%H:%M:%S}%{$reset_color%}"
_time=$_time_enabled

# User part, color coded by privileges
local _user="%(!.%{$fg[red]%}.%{$fg[green]%})%n"
# Hostname part.
local _host="%{$fg[blue]%}%m"
# Compacted $PWD
local _pwd="%{$fg[magenta]%}%3~"
# Backgrounded jobs - display when at least one job is running backgrounded
local _jobs="%(1j.%{$fg_bold[red]%}%j .)"
# Separators
local _at="%{$fg_bold[black]%}@"
local _colon="%{$fg_bold[black]%}:"
local _end="%(!.%{$fg[red]%}.%{$fg_bold[black]%})%#%{$fg_bold[black]%}>%{$reset_color%}"

GIT_TOPLEVEL=$(git rev-parse --show-toplevel)

# Git info
function _us_git_part() {
    local _branch=$(current_branch)
    if [[ -n "$_branch" ]]; then
        echo "%{$fg[red]%}$_branch $(git_prompt_status)"
    fi
}

# Display exit code when the previous command exited with an error
_rc_enabled="%(?.. %{$fg[red]%}%? ↵%{$reset_color%})"
_rc_disabled=""
_rc=$_rc_enabled

# Current rbenv ruby version
function _ruby_version() {
    echo -n "%{$fg[green]%}"
    rbenv local 2>/dev/null || rbenv global
}

# am I recording?
function _script_running() {
    local _pproc=$(ps -p $(ps -p $$ -o ppid=) -o comm=)
    if [ $_pproc = "script" ]; then
        echo -n "%{$fg[red]%}RECORDING "
    fi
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

## Prompts

PROMPT='${_time} ${_user}${_at}${_host}${_colon}${_pwd} $(_ruby_version) $(_us_git_part)${_jobs}$(_script_running)${_end} '
RPS1='$(vi_mode_prompt_info)${_rc}$(have_krb5_ticket)'
