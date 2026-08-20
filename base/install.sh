#!/bin/bash

set -euo pipefail

if [ "${DEVCONTAINER:-false}" = "true" ]; then
  # obliterate everything that conflicts with the stow
  for file in $(ls --color=never "$(basename $(dirname $0))"); do
    target_file="~/${file}"
    [ -f "${target_file}" ] && echo "removing ${target_file}" || echo "${target_file} does not exist"
    rm -f "${target_file}"
  done
fi

stow --verbose --ignore "$(basename $0)" --ignore "devcontainer-feature.json" --target ~ "$(basename $(dirname $0))"

chsh -s $(which zsh)
