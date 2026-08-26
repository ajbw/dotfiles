#!/bin/bash

set -eou pipefail

cd "$(basename $(dirname $0))"

if [ "${DEVCONTAINER:-false}" = "true" ]; then
  username="${_REMOTE_USER}"
  home_dir="${_REMOTE_USER_HOME}"
  stow_from="${home_dir}/dotfiles"

  # obliterate everything that conflicts with the stow
  for file in $(find . -type f | cut -d/ -f2-); do
    target_file="${home_dir}/${file}"
    [ -f "${target_file}" ] && echo "removing ${target_file}" || echo "${target_file} does not exist"
    rm -f "${target_file}"
  done

  su - -c "cp -r $(pwd) ${stow_from}" "${username}"
else
  username="${USER}"
  home_dir="${HOME}"
  stow_from="$(pwd -P)"
fi

command="stow --verbose --ignore $(basename $0) --ignore 'devcontainer-feature.*' --target ${home_dir} ."

if [ "${DEVCONTAINER:-false}" = "true" ]; then
  su - -c "cd ${stow_from} && ${command}" "${username}"
else
  cd $stow_from
  command $command
fi
