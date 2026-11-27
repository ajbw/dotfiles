#!/bin/bash

set -eou pipefail

cd "$(basename $(dirname $0))"

if [ "${DEVCONTAINER:-false}" = "true" ]; then
  home_dir="${_REMOTE_USER_HOME:-/home/vscode}"
  export stow_from="${home_dir}/dotfiles"
else
  home_dir=${HOME}
  export stow_from="$(pwd -P)"
fi

if [ ! -d "${stow_from}" ]; then
  echo "looks like dotfiles weren't copied in to ${stow_from}"
  exit 1
fi

(
  cd ${stow_from}

  if [ "${DEVCONTAINER:-false}" = "true" ]; then
    # obliterate everything that conflicts with the stow
    for file in $(find src -type f | cut -d/ -f2-); do
      target_file="${home_dir}/${file}"
      [ -f "${target_file}" ] && echo "removing ${target_file}" || echo "${target_file} does not exist"
      rm -f "${target_file}"
    done
  fi

  # copy files
  stow --verbose --target "${home_dir}" src
)

# Claude Code config (CLAUDE.md, skills) is version controlled in its own repo; clone it if
# needed (gh is authenticated by now: it cloned this repo), then symlink it in. The remote is
# set to the SSH URL, with git rewriting it to HTTPS because SSH isn't available in the
# container. A failed clone only skips this step.
if [ "${DEVCONTAINER:-false}" = "true" ]; then
  claude_repo="${CLAUDE_REPO:-/workspace/claude}"
  claude_gh_repo="${CLAUDE_GH_REPO:-ajbw/vigilant-fortnight}"
  if [ ! -e "${claude_repo}" ]; then
    if gh repo clone "${claude_gh_repo}" "${claude_repo}"; then
      git -C "${claude_repo}" remote set-url origin "git@github.com:${claude_gh_repo}.git"
      git -C "${claude_repo}" config url.https://github.com/.insteadOf git@github.com:
    else
      echo "failed to clone ${claude_gh_repo} to ${claude_repo}"
    fi
  fi
  if [ -x "${claude_repo}/install.sh" ]; then
    CLAUDE_CONFIG_DIR="${CLAUDE_CONFIG_DIR:-${home_dir}/.claude}" "${claude_repo}/install.sh"
  else
    echo "${claude_repo}/install.sh not found; skipping Claude Code config"
  fi
fi
