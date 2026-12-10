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

# Move existing files that would conflict with the stow out of the way: symlinks are removed, other
# files are moved aside to <file>.bak.<timestamp>. Files already stowed (resolving to the source in
# src/, possibly via a folded directory symlink) are left alone.
move_aside() { # move_aside <source> <target>
  if [ "$(realpath -q "$2")" = "$(realpath "$1")" ]; then
    return
  elif [ -L "$2" ]; then
    echo "removed existing symlink $2 -> $(readlink "$2")"
    rm "$2"
  elif [ -e "$2" ]; then
    mv "$2" "$2.bak.$(date +%Y%m%d%H%M%S)"
    echo "moved existing $2 aside"
  fi
}

if [ "${in_devcontainer}" = "true" ]; then
  find src -type f -print0 | while IFS= read -r -d '' file; do
    move_aside "${file}" "${home_dir}/${file#src/}"
  done
fi

# Link files from the dotfiles/src directory to the home directory
stow --verbose --target "${home_dir}" src

# Render templates/ (private values from GitHub variables) into the home directory
scripts/render-templates.sh "${home_dir}"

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
