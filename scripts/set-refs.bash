#!/usr/bin/env bash
# scripts/set-refs.bash
# Set the ref of changed workflows and actions in *.md and examples/.
#   usage: set-refs.bash <base revision> <head branch> <new ref>
set -euo pipefail

base=$1 head=$2 ref=$3

# shellcheck disable=SC2001
esc() { sed 's/[][\.*^$+?(){}|#]/\\&/g' <<< "$1"; }

declare -A changed=()

# Component of a file: the workflow file or the action directory
component() {
  local f=$1 d
  case $f in
    *.md) ;;
    .github/workflows/*.yml | .github/workflows/*.yaml) echo "$f" ;;
    .github/actions/*)
      d=$(dirname "$f")
      while [[ $d != .github/actions ]]; do
        if [[ -f $d/action.yml || -f $d/action.yaml ]]; then
          echo "$d"
          return
        fi
        d=$(dirname "$d")
      done
      ;;
  esac
}

diff_files=$(git diff --name-only "$base...HEAD")
while read -r f; do
  c=$(component "$f")
  if [[ -n $c ]]; then changed[$c]=1; fi
done <<< "$diff_files"

# A caller of a changed component through "$/" is changed too
mapfile -t sources < <(git ls-files '.github/workflows/*.y*ml' '.github/actions/*action.y*ml')
grown=1
while ((grown)); do
  grown=0
  for f in "${sources[@]}"; do
    c=$(component "$f")
    if [[ -z $c || -n ${changed[$c]:-} ]]; then continue; fi
    for dep in "${!changed[@]}"; do
      if grep -qE "uses:[[:space:]]*[\"']?\\\$/$(esc "$dep")([\"'[:space:]]|\$)" "$f"; then
        changed[$c]=1
        grown=1
        break
      fi
    done
  done
done

args=()
end='($|[^A-Za-z0-9._/-])'
for c in "${!changed[@]}"; do
  echo "changed: $c"
  args+=(-e "s#(greengage-ci/$(esc "$c")(/action\.ya?ml)?)@(<tag>|[A-Za-z0-9._/-]+)#\1@$ref#gI")
done
# Refs to this branch that stay after a change was reverted
if [[ $ref != "$head" ]]; then
  args+=(-e "s#(greengage-ci/\.github/[^@[:space:]\`]+)@$(esc "$head")$end#\1@$ref\2#gI")
fi

if ((${#args[@]} == 0)); then exit 0; fi

git ls-files -z '*.md' 'examples/*.yml' 'examples/*.yaml' |
  xargs -0 -r sed -i -E "${args[@]}"
