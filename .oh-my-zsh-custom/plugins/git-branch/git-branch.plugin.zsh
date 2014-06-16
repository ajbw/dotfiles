function git_branch_name {
    local ref=$(command git symbolic-ref HEAD 2> /dev/null) || \
    local ref=$(command git rev-parse --short HEAD 2> /dev/null)
    echo "${ref#refs/heads/}"
}
