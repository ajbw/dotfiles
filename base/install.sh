#!/bin/bash

set -eou pipefail

pwd
cd "$(basename $(dirname $0))"
working_dir="$(pwd -P)"
echo ${working_dir}

echo "WORKING:"
ls -al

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

command="stow --verbose --ignore $(basename $0) --ignore 'devcontainer-feature.*' --target ${home_dir} ."
echo $command

echo BEFORE:
ls -al ${home_dir}

if [ "${DEVCONTAINER:-false}" = "true" ]; then
  su - -c "cd ${working_dir} && ${command}" "${username}"
else
  command $command
fi

echo AFTER:
ls -al ${home_dir}

exit 1
