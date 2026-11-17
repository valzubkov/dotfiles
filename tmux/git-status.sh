#!/bin/bash
# Git information for tmux's active pane. Compatible with macOS Bash 3.2.
# Line totals are the net change from HEAD,
# including new, non-ignored files. Binary changes have no line count.

export GIT_OPTIONAL_LOCKS=0
cd -- "${1:-.}" 2>/dev/null || exit 0
root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd -- "$root" || exit 0

branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null)
if [ -z "$branch" ]; then
  branch="@$(git rev-parse --short HEAD 2>/dev/null)"
fi
# Escape tmux formatting characters in branch names.
branch=${branch//#/##}

added=0
removed=0
has_head=0
git rev-parse --verify HEAD >/dev/null 2>&1 && has_head=1

add_stats() {
  local additions deletions pathname
  while IFS=$'\t' read -r additions deletions pathname; do
    case "$additions:$deletions" in
      *[!0-9:]* | : | :*) continue ;;
    esac
    [ -n "$additions" ] && [ -n "$deletions" ] || continue
    added=$((added + additions))
    removed=$((removed + deletions))
  done
}

if [ "$has_head" -eq 1 ]; then
  add_stats < <(git diff --no-ext-diff --no-textconv --numstat HEAD -- 2>/dev/null)
fi

while IFS= read -r -d '' entry; do
  status=${entry:0:2}
  path=${entry:3}

  # Rename/copy records contain a second NUL-delimited path.
  case "$status" in
    *R* | *C*) IFS= read -r -d '' original_path ;;
  esac

  # HEAD already accounts for tracked files. New files need their own diff.
  if [ "$status" = '??' ] || [ "$has_head" -eq 0 ]; then
    if [ -f "$path" ] || [ -L "$path" ]; then
      add_stats < <(git diff --no-ext-diff --no-textconv --no-index --numstat -- /dev/null "$path" 2>/dev/null)
    fi
  fi
done < <(git status --porcelain=v1 -z --untracked-files=all 2>/dev/null)

printf '#[fg=blue] %s  #[fg=green]+%s #[fg=red]-%s#[default]' \
  "$branch" "$added" "$removed"
