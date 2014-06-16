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
