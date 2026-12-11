#!/bin/bash
# Claude Code config (CLAUDE.md, skills, handoff notes) is version controlled in its own repo; clone
# it if needed (gh must be authenticated), then run its install script to symlink it in. The repo to
# clone is this repo's GitHub Actions variable CLAUDE_GH_REPO (owner/name; gh works out this repo
# from the checkout's remote). A failed lookup or clone only skips this step.
#
# Usage: scripts/setup-claude.sh [HOME_DIR]   (default: $HOME)
# Env:   CLAUDE_REPO (default: /workspace/claude), CLAUDE_GH_REPO (overrides the variable),
#        CLAUDE_CONFIG_DIR (default: HOME_DIR/.claude)

set -eou pipefail

home_dir="${1:-${HOME}}"
claude_repo="${CLAUDE_REPO:-/workspace/claude}"

cd "$(dirname "$0")/.."

if [ ! -e "${claude_repo}" ]; then
  claude_gh_repo="${CLAUDE_GH_REPO:-$(gh variable get CLAUDE_GH_REPO 2>/dev/null || true)}"
  if [ -z "${claude_gh_repo}" ]; then
    echo "couldn't get variable CLAUDE_GH_REPO for this repo; not cloning Claude Code config"
  else
    gh repo clone "${claude_gh_repo}" "${claude_repo}" \
      || echo "failed to clone ${claude_gh_repo} to ${claude_repo}"
  fi
fi
if [ -x "${claude_repo}/install.sh" ]; then
  CLAUDE_CONFIG_DIR="${CLAUDE_CONFIG_DIR:-${home_dir}/.claude}" "${claude_repo}/install.sh"
else
  echo "${claude_repo}/install.sh not found; skipping Claude Code config"
fi
