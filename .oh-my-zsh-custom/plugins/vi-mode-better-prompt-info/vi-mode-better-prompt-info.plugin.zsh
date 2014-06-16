if [[ "$MODE_INDICATOR" == "" ]]; then
  MODE_INDICATOR="%{$fg_bold[red]%}<%{$fg[red]%}<<%{$reset_color%}"
fi

if [[ "$INS_MODE_INDICATOR" == "" ]]; then
  INS_MODE_INDICATOR="%{$fg_bold[green]%}<%{$fg[green]%}<<%{$reset_color%}"
fi

function vi_mode_better_prompt_info() {
  if [ "$KEYMAP" = "vicmd" ]; then
      echo $MODE_INDICATOR
  else
      echo $INS_MODE_INDICATOR
  fi
}
