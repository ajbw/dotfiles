#!/bin/bash

set -euo pipefail

cd "$(basename $(dirname $0))"

if [ "${DEVCONTAINER:-false}" = "true" ]; then
  # obliterate everything that conflicts with the stow
  for file in $(find . -type f | cut -d/ -f2-); do
    target_file="${HOME}/${file}"
    [ -f "${target_file}" ] && echo "removing ${target_file}" || echo "${target_file} does not exist"
    rm -f "${target_file}"
  done
fi

stow --verbose --ignore "$(basename $0)" "stow.sh" --ignore "devcontainer-feature.json" --target ~ .

chsh -s $(which zsh) vscode
