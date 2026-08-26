#!/bin/bash

set -eou pipefail

cd "$(basename $(dirname $0))"

if [ "${DEVCONTAINER:-false}" = "true" ]; then
  username="${_REMOTE_USER}"
  home_dir="${_REMOTE_USER_HOME}"
  stow_from="${home_dir}/.dotfiles"

  su - -c "cp -r $(pwd) ${stow_from}" "${username}"

  # the actual stow will happen in `postStart` using this script:
  cp stow.sh /usr/local/bin/stow-dotfiles
  chmod +rx /usr/local/bin/stow-dotfiles
else
  username="${USER}"
  home_dir="${HOME}"
  stow_from="$(pwd -P)"

  cd "${stow_from}"
  stow --verbose --ignore $(basename $0) --ignore 'devcontainer-feature.*' --target "${home_dir}" .
fi
