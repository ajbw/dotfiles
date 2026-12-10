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

# Render templates/ into the home directory (as files, not links), replacing each ___NAME___ with the
# value of this repo's GitHub Actions variable NAME. All variables are fetched in one call; set them
# with `gh variable set NAME -R <repo>`. A failed fetch, or a template with a placeholder that has no
# variable, leaves the existing rendered file alone.
render_templates() {
  local repo="${DOTFILES_GH_REPO:-ajbw/dotfiles}" vars template out missing
  vars=$(mktemp)
  if ! gh variable list -R "${repo}" --json name,value -q '.[] | "\(.name)\t\(.value)"' > "${vars}"; then
    echo "couldn't fetch variables from ${repo}; templates not rendered"
    rm -f "${vars}"
    return
  fi
  find templates -type f -print0 | while IFS= read -r -d '' template; do
    out="${home_dir}/${template#templates/}"
    mkdir -p "$(dirname "${out}")"
    awk -F'\t' '
      NR == FNR { v["___" $1 "___"] = substr($0, length($1) + 2); next }
      {
        for (k in v) {
          rest = $0; line = ""
          while ((i = index(rest, k))) { line = line substr(rest, 1, i - 1) v[k]; rest = substr(rest, i + length(k)) }
          $0 = line rest
        }
        print
      }' "${vars}" "${template}" > "${out}.tmp"
    missing=$(grep -oE '___[A-Z0-9_]+___' "${out}.tmp" | sort -u | tr '\n' ' ' || true)
    if [ -n "${missing}" ]; then
      echo "not rendering ${out}: no variable for ${missing}"
      rm -f "${out}.tmp"
    else
      mv -f "${out}.tmp" "${out}" # replaces the file (or a stale symlink) in one step
      echo "rendered ${out}"
    fi
  done
  rm -f "${vars}"
}
render_templates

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
