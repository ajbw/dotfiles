#!/bin/bash
# Render templates/ into the home directory (as files, not links), replacing each ___<NAME>___ with the
# value of this repo's GitHub Actions variable NAME. All variables are fetched in one call; set them
# with `gh variable set NAME -R <repo>`. A failed fetch, or a template with a placeholder that has no
# variable, leaves the existing rendered file alone.
#
# Usage: scripts/render-templates.sh [HOME_DIR]   (default: $HOME)
# Env:   DOTFILES_GH_REPO (default: ajbw/dotfiles)

set -eou pipefail

home_dir="${1:-${HOME}}"
repo="${DOTFILES_GH_REPO:-ajbw/dotfiles}"

cd "$(dirname "$0")/.."

vars=$(mktemp)
trap 'rm -f "${vars}"' EXIT
if ! gh variable list -R "${repo}" --json name,value -q '.[] | "\(.name)\t\(.value)"' > "${vars}"; then
  echo "couldn't fetch variables from ${repo}; templates not rendered"
  exit 0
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
