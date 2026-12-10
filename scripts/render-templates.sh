#!/bin/bash
# Render templates/ into the home directory (as files, not links), replacing each ${NAME} with the
# value of this repo's GitHub Actions variable NAME (gh works out the repo from the checkout's
# remote), using envsubst. All variables are fetched in one call; set them with `gh variable set
# NAME`. A failed fetch, or a template with a placeholder that has no variable, leaves the existing
# rendered file alone.
#
# Usage: scripts/render-templates.sh [HOME_DIR]   (default: $HOME)

set -eou pipefail

home_dir="${1:-${HOME}}"

cd "$(dirname "$0")/.."

# One line per variable: `export NAME='value'`, then `names='${A} ${B} ...'` (the variables envsubst
# may replace, so anything else that looks like ${...} is left alone).
if ! defs=$(gh variable list --json name,value -q '
    (.[] | "export \(.name)=\(.value | @sh)"),
    "names=\(map("${\(.name)}") | join(" ") | @sh)"'); then
  echo "couldn't fetch variables for this repo; templates not rendered"
  exit 0
fi
eval "${defs}"

find templates -type f -print0 | while IFS= read -r -d '' template; do
  out="${home_dir}/${template#templates/}"
  missing=$(envsubst -v "$(cat "${template}")" | while read -r v; do
    [[ " ${names} " == *" \${${v}} "* ]] || echo -n "${v} "
  done)
  if [ -n "${missing}" ]; then
    echo "not rendering ${out}: no variable for ${missing}"
    continue
  fi
  mkdir -p "$(dirname "${out}")"
  envsubst "${names}" < "${template}" > "${out}.tmp"
  mv -f "${out}.tmp" "${out}" # replaces the file (or a stale symlink) in one step
  echo "rendered ${out}"
done
