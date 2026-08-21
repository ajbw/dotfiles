#!/bin/bash

set -eou pipefail

set -x

cd "$(basename $(dirname $0))"

if [ "${DEVCONTAINER:-false}" = "true" ]; then
  username="${_REMOTE_USER}"
  home_dir="${_REMOTE_USER_HOME}"

  # obliterate everything that conflicts with the stow
  for file in $(find . -type f | cut -d/ -f2-); do
    target_file="${home_dir}/${file}"
    [ -f "${target_file}" ] && echo "removing ${target_file}" || echo "${target_file} does not exist"
    rm -f "${target_file}"
  done
else
  username="${USER}"
  home_dir="${HOME}"
fi

command="stow --verbose --ignore $(basename $0) install.sh --ignore devcontainer-feature.json --target ${home_dir} ."

if [ "${DEVCONTAINER:-false}" = "true" ]; then
  su - "${username}" -- $command
else
  command $command
fi
