#!/bin/bash

set -euo pipefail

stow --target ~ base -v

if [ -n "$1" ]; then
  stow --target ~ "$1" -v
fi

chsh -s $(which zsh)
