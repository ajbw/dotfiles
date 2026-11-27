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
# needed, then symlink it in. Cloning uses HTTPS (gh credentials; SSH isn't available in the
# container) but keeps the SSH remote URL. A failed clone only skips this step.
if [ "${DEVCONTAINER:-false}" = "true" ]; then
  claude_repo="${CLAUDE_REPO:-/workspace/claude}"
  claude_remote="${CLAUDE_REPO_REMOTE:-git@github.com:ajbw/vigilant-fortnight.git}"
  https_rewrite='url.https://github.com/.insteadOf=git@github.com:'
  if [ ! -e "${claude_repo}" ]; then
    if git -c "${https_rewrite}" clone "${claude_remote}" "${claude_repo}"; then
      git -C "${claude_repo}" config "${https_rewrite%%=*}" "${https_rewrite#*=}"
    else
      echo "failed to clone ${claude_remote} to ${claude_repo}"
    fi
  fi
  if [ -x "${claude_repo}/install.sh" ]; then
    CLAUDE_CONFIG_DIR="${CLAUDE_CONFIG_DIR:-${home_dir}/.claude}" "${claude_repo}/install.sh"
  else
    echo "${claude_repo}/install.sh not found; skipping Claude Code config"
  fi
fi
