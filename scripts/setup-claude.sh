#!/bin/bash
# Claude Code config (CLAUDE.md, skills, handoff notes) is version controlled in its own repo; clone
# it if needed (gh must be authenticated), then run its install script to symlink it in. A failed
# clone only skips this step.
#
# Usage: scripts/setup-claude.sh [HOME_DIR]   (default: $HOME)
# Env:   CLAUDE_REPO (default: /workspace/claude), CLAUDE_GH_REPO (default: ajbw/vigilant-fortnight),
#        CLAUDE_CONFIG_DIR (default: HOME_DIR/.claude)

set -eou pipefail

home_dir="${1:-${HOME}}"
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
