function have_krb5_ticket() {
    if ! klist &>/dev/null; then
        echo $ZSH_THEME_KRB5_NO_TICKET
    else
        echo $ZSH_THEME_KRB5_HAVE_TICKET
    fi
}
