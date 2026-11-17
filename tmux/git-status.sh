#!/usr/bin/env bash

set -u

working_directory=${1:-.}

git -C "$working_directory" rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

branch=$(git -C "$working_directory" symbolic-ref --quiet --short HEAD 2>/dev/null)
if [[ -z $branch ]]; then
  branch=$(git -C "$working_directory" rev-parse --short HEAD 2>/dev/null) || exit 0
fi

state=$(git -C "$working_directory" status --short 2>/dev/null)
if [[ -n $state ]]; then
  printf 'git:%s*' "$branch"
else
  printf 'git:%s' "$branch"
fi
