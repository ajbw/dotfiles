#!/bin/bash

set -eou pipefail

if [ "${DEVCONTAINER:-false}" = "false" ]; then
  echo "this is only safe to run in ephemeral dev containers"
  exit 1
fi

PROJECT="${1:-}"
if [ -z "${PROJECT}" ]; then
  echo "provide the project name to stow as an argument on the commandline"
  exit 1
fi

username="${_REMOTE_USER:-vscode}"
home_dir="${_REMOTE_USER_HOME:-/home/vscode}"
stow_from="${home_dir}/.dotfiles"

if [ ! -d "${stow_from}" ]; then
  echo "looks like dotfiles weren't copied in to ${stow_from}"
  exit 1
elif [ ! -d "${stow_from}/${PROJECT}" ]; then
  ls -alR "${stow_from}"
  echo "${PROJECT} doesn't exist in ${stow_from}"
  exit 1
fi

# obliterate everything that conflicts with the stow
for file in $(find . -type f | cut -d/ -f2-); do
  target_file="${home_dir}/${file}"
  [ -f "${target_file}" ] && echo "removing ${target_file}" || echo "${target_file} does not exist"
  rm -f "${target_file}"
done

# copy files
command="stow --verbose --ignore $(basename $0) --ignore 'devcontainer-feature.*' --target ${home_dir} ${PROJECT}"
su - -c "cd ${stow_from} && ${command}" "${username}"

