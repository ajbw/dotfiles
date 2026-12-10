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

# Remove existing files that will conflict with the stow
if [ "${in_devcontainer}" = "true" ]; then
  # Find them
  files_to_remove=$(find src -type f | cut -d/ -f2- | tr '\n' '\0' | xargs -0 -I% ls -1df ${home_dir}/% 2>/dev/null || exit 0)

  if [ -n "${files_to_remove}" ]; then
    # Obliterate them
    echo "Removing existing files that will conflict with stow:"
    echo "${files_to_remove}"
    for file in ${files_to_remove}; do
      rm -f "${file}"
    done
  fi
fi

# Link files from the dotfiles/src directory to the home directory
stow --verbose --target "${home_dir}" src

# Claude Code config (CLAUDE.md, skills, handoff notes) is version controlled in its own repo; clone
# it if needed (gh is authenticated by now: it cloned this repo), then symlink it in. A failed clone
# only skips this step.
if [ "${in_devcontainer}" = "true" ]; then
  claude_repo="${CLAUDE_REPO:-/workspace/claude}"
  claude_gh_repo="${CLAUDE_GH_REPO:-ajbw/vigilant-fortnight}"
  if [ ! -e "${claude_repo}" ]; then
    gh repo clone "${claude_gh_repo}" "${claude_repo}" \
      || echo "failed to clone ${claude_gh_repo} to ${claude_repo}"
  fi
  if [ -x "${claude_repo}/install.sh" ]; then
    CLAUDE_CONFIG_DIR="${CLAUDE_CONFIG_DIR:-${home_dir}/.claude}" "${claude_repo}/install.sh"
  else
    echo "${claude_repo}/install.sh not found; skipping Claude Code config"
  fi
fi
