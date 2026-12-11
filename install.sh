#!/bin/bash

set -eou pipefail

cd "$(basename $(dirname $0))"

# Get the lay of the land
in_devcontainer="${DEVCONTAINER:-false}"
home_dir=$([ "${in_devcontainer}" = "true" ] && echo "${_REMOTE_USER_HOME:-/home/vscode}" || echo "${HOME}")
dotfiles_dir=$([ "${in_devcontainer}" = "true" ] && echo "${home_dir}/dotfiles" || echo "$(pwd -P)")

if [ ! -d "${dotfiles_dir}" ]; then
  echo "looks like dotfiles weren't cloned into ${dotfiles_dir}"
  exit 1
fi

cd ${dotfiles_dir}

# Link files from the dotfiles/src directory to the home directory. In devcontainers, existing files
# that conflict are replaced: stow --adopt moves each one into src/ (in place of the repo's version)
# and links it, then a hard reset discards the adopted contents, restoring the repo's versions.
# --adopt doesn't handle symlinks, so ones pointing elsewhere are removed first.
if [ "${in_devcontainer}" = "true" ]; then
  if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
    echo "dotfiles repo has uncommitted changes, which the reset after stow --adopt would discard;"
    echo "commit or stash them first"
    exit 1
  fi
  find src -type f -print0 | while IFS= read -r -d '' file; do
    target="${home_dir}/${file#src/}"
    if [ -L "${target}" ] && [ "$(realpath -q "${target}")" != "$(realpath "${file}")" ]; then
      echo "removed existing symlink ${target} -> $(readlink "${target}")"
      rm "${target}"
    fi
  done
  stow --adopt --verbose --target "${home_dir}" src
  if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
    echo "replacing existing files in ${home_dir}:"
    git status --short --untracked-files=no
    git reset --quiet --hard
  fi
else
  stow --verbose --target "${home_dir}" src
fi

# Render templates/ (private values from GitHub variables) into the home directory
scripts/render-templates.sh "${home_dir}"

# Claude Code config (devcontainers only)
if [ "${in_devcontainer}" = "true" ]; then
  scripts/setup-claude.sh "${home_dir}"
fi
