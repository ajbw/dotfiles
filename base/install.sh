#!/bin/bash

set -euo pipefail

stow --verbose --ignore "$(basename $0)" --ignore "devcontainer-feature.json" --target ~ "$(basename $(dirname $0))"

chsh -s $(which zsh)
