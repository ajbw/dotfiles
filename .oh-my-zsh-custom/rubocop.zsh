function rubocop() {
    toplevel=$(git rev-parse --show-toplevel 2>/dev/null)
    if [[ $? == 0 ]] && [ -f ${toplevel}/Gemfile_rubocop ]; then
        current=$(rbenv local)
        rbenv local 2.2.7 && /usr/local/opt/rbenv/shims/rubocop $*
        rbenv local $current
    else
        /usr/local/opt/rbenv/shims/rubocop $*
    fi
}
