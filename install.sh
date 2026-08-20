#!/bin/bash

set -eou pipefail

base/install.sh

if [ "${DEVCONTAINER:-false}" = "false" ]; then
  gui/install.sh
fi
