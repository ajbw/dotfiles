#!/bin/bash

set -eou pipefail

if [ "${DEVCONTAINER:-false}" = "true" ]; then
  username="${_REMOTE_USER:-vscode}"
  home_dir="${_REMOTE_USER_HOME:-/home/vscode}"
  stow_from="${home_dir}/.dotfiles"

  if [ ! -d "${stow_from}" ]; then
    echo "looks like dotfiles weren't copied in to ${stow_from}"
    exit 1
  fi

  # obliterate everything that conflicts with the stow
  for file in $(find src -type f | cut -d/ -f2-); do
    target_file="${home_dir}/${file}"
    [ -f "${target_file}" ] && echo "removing ${target_file}" || echo "${target_file} does not exist"
    rm -f "${target_file}"
  done
fi

# copy files
cd ${stow_from}
stow --verbose --target "${home_dir}" src
