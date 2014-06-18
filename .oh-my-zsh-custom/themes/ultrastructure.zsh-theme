# the idea of this theme is to contain a lot of info in a small string, by
# compressing some parts and colorcoding, which bring useful visual cues,
# while limiting the amount of colors and such to keep it easy on the eyes.
# When a command exited >0, the timestamp will be in red and the exit code
# will be on the right edge.
# The exit code visual cues will only display once.
# (i.e. they will be reset, even if you hit enter a few times on empty command prompts)

BASE16_SCHEME="chalk"
BASE16_VARIANT="dark"

# Local time, color coded by last return code
time_enabled="%(?.%{$fg_bold[black]%}.%{$fg[red]%})%D{%H:%M:%S}%{$reset_color%}"
time_disabled="%{$fg[green]%}%*%{$reset_color%}"
time=$time_enabled

# User part, color coded by privileges
local user="%(!.%{$fg[red]%}.%{$fg[green]%})%n%{$reset_color%}"

# Hostname part.
local host="%{$fg[blue]%}%m%{$reset_color%}"

# Compacted $PWD
local pwd="%{$fg[magenta]%}%3~%{$reset_color%}"

# Backgrounded jobs
local jobs="%(1j.%{$fg_bold[red]%}%j .)"

# Separators
local _at="%{$fg_bold[black]%}@"
local _colon="%{$fg_bold[black]%}:"
# End marker
local endmarker="%(!.%{$fg[red]%}.%{$fg_bold[black]%})%#%{$fg_bold[black]%}>%{$reset_color%}"

# Git info
function _us_git_part() {
    local _branch=$(current_branch)
    if [[ -n "$_branch" ]]; then
        echo "%{$fg[red]%}$_branch $(git_prompt_status) "
    fi
}

PROMPT='${time} ${user}${_at}${host}${_colon}${pwd} $(_us_git_part)${jobs}${endmarker} '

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

# elaborate exitcode on the right when >0
return_code_enabled="%(?.. %{$fg[red]%}%? ↵%{$reset_color%})"
return_code_disabled=
return_code=$return_code_enabled

ZSH_THEME_KRB5_NO_TICKET=" %{$fg[red]%}⚠ %{$reset_color%}"

MODE_INDICATOR=" %{$fg_bold[red]%}✍ %{$reset_color%}"
INS_MODE_INDICATOR=" %{$fg_bold[green]%}✍ %{$reset_color%}"

RPS1='$(vi_mode_prompt_info)${return_code}$(have_krb5_ticket)'

function accept-line-or-clear-warning () {
	if [[ -z $BUFFER ]]; then
		time=$time_disabled
		return_code=$return_code_disabled
	else
		time=$time_enabled
		return_code=$return_code_enabled
	fi
	zle accept-line
}
zle -N accept-line-or-clear-warning
bindkey '^M' accept-line-or-clear-warning
