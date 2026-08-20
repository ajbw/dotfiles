#!/bin/bash

set -euo pipefail

stow --target ~ base -v

if [ "${1:-unset}" != "unset" ]; then
  stow --target ~ "$1" -v
fi

chsh -s $(which zsh)
