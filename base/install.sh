#!/bin/bash

set -euo pipefail

if [ "${DEVCONTAINER:-false}" = "true" ]; then
  # obliterate everything that conflicts with the stow
  for file in $(git ls-files); do
    rm "~/${file}"
  done
fi

stow --verbose --ignore "$(basename $0)" --ignore "devcontainer-feature.json" --target ~ "$(basename $(dirname $0))"

chsh -s $(which zsh)
