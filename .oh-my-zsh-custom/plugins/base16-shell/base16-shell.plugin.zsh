BASE16_SCHEME=${BASE16_SCHEME:-"default"}
BASE16_VARIANT=${BASE16_VARIANT:="dark"}
BASE16_SHELL=${BASE16_SHELL:-"$(dirname $0)/base16-shell/base16-${BASE16_SCHEME}.${BASE16_VARIANT}.sh"}

if [[ -s $BASE16_SHELL ]] ; then
    . $BASE16_SHELL
else
    echo "base16-shell: couldn't find $BASE16_SHELL, where is your base16-shell clone?"
fi
