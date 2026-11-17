#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bash scripts/install.sh [--check | --apply] [--profile server | workstation]
                               [--shell-rc PATH]

Modes:
  --check       Report what would change without writing anything (default).
  --apply       Back up conflicts, create links, and apply managed preferences.

Profiles:
  server        tmux, Neovim, Starship, and shell setup (default).
  workstation   Server profile plus Alacritty.

Options:
  --shell-rc    Shell startup file to update (default: ~/.bashrc).
  -h, --help    Show this help.
EOF
}

mode=check
profile=server
target_home=${DOTFILES_TARGET_HOME:-$HOME}
shell_rc=${DOTFILES_SHELL_RC:-"$target_home/.bashrc"}

while (($# > 0)); do
  case "$1" in
    --check)
      mode=check
      ;;
    --apply)
      mode=apply
      ;;
    --profile)
      if (($# < 2)); then
        printf 'Missing value for --profile\n' >&2
        exit 64
      fi
      profile=$2
      shift
      ;;
    --shell-rc)
      if (($# < 2)); then
        printf 'Missing value for --shell-rc\n' >&2
        exit 64
      fi
      shell_rc=$2
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n\n' "$1" >&2
      usage >&2
      exit 64
      ;;
  esac
  shift
done

case "$profile" in
  server | workstation) ;;
  *)
    printf 'Unknown profile: %s\n' "$profile" >&2
    exit 64
    ;;
esac

if [[ $shell_rc != "$target_home"/* ]]; then
  printf 'Shell startup file must be inside the target home: %s\n' "$shell_rc" >&2
  exit 64
fi

script_directory=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repository_root=$(cd -- "$script_directory/.." && pwd -P)

pending_count=0
conflict_count=0
change_count=0
backup_root=

ensure_backup_root() {
  if [[ -z $backup_root ]]; then
    backup_root="$target_home/.local/state/dotfiles/backups/$(date -u +%Y%m%dT%H%M%SZ)-$$"
    mkdir -p -- "$backup_root"
  fi
}

home_relative_path() {
  local target=$1
  if [[ $target != "$target_home"/* ]]; then
    printf 'Refusing to back up a path outside the target home: %s\n' "$target" >&2
    exit 1
  fi
  printf '%s' "${target#"$target_home"/}"
}

back_up_path() {
  local target=$1
  local relative backup

  ensure_backup_root
  relative=$(home_relative_path "$target")
  backup="$backup_root/$relative"
  mkdir -p -- "$(dirname -- "$backup")"
  mv -- "$target" "$backup"
  printf 'BACKUP  %s -> %s\n' "$target" "$backup"
}

back_up_file_copy() {
  local target=$1
  local relative backup

  ensure_backup_root
  relative=$(home_relative_path "$target")
  backup="$backup_root/$relative"
  mkdir -p -- "$(dirname -- "$backup")"
  cp -p -- "$target" "$backup"
  printf 'BACKUP  %s -> %s\n' "$target" "$backup"
}

manage_link() {
  local source=$1
  local target=$2
  local current

  if [[ ! -e $source ]]; then
    printf 'Missing repository source: %s\n' "$source" >&2
    exit 1
  fi

  if [[ -L $target ]]; then
    current=$(readlink -- "$target")
    if [[ $current == "$source" ]]; then
      printf 'OK      %s\n' "$target"
      return
    fi
  fi

  if [[ -e $target || -L $target ]]; then
    if [[ $mode == check ]]; then
      printf 'CONFLICT %s\n' "$target"
      ((conflict_count += 1))
      return
    fi
    back_up_path "$target"
  elif [[ $mode == check ]]; then
    printf 'MISSING  %s\n' "$target"
    ((pending_count += 1))
    return
  fi

  mkdir -p -- "$(dirname -- "$target")"
  ln -s -- "$source" "$target"
  printf 'LINK    %s -> %s\n' "$target" "$source"
  ((change_count += 1))
}

manage_shell_loader() {
  local marker='# >>> dotfiles managed shell >>>'
  local end_marker='# <<< dotfiles managed shell <<<'
  local legacy_marker='# >>> dotfiles managed aliases >>>'
  local legacy_end_marker='# <<< dotfiles managed aliases <<<'
  local loader='. "$HOME/.config/shell/init.sh"'
  local temporary_file

  if [[ -f $shell_rc ]] && grep -Fq -- "$marker" "$shell_rc" && \
    grep -Fq -- "$loader" "$shell_rc"; then
    printf 'OK      %s contains the shell loader\n' "$shell_rc"
    return
  fi

  if [[ $mode == check ]]; then
    printf 'MISSING  shell loader in %s\n' "$shell_rc"
    ((pending_count += 1))
    return
  fi

  if [[ -e $shell_rc ]]; then
    if [[ ! -f $shell_rc ]]; then
      printf 'Refusing to edit a non-file shell startup path: %s\n' "$shell_rc" >&2
      exit 1
    fi
    back_up_file_copy "$shell_rc"
  else
    mkdir -p -- "$(dirname -- "$shell_rc")"
    touch -- "$shell_rc"
  fi

  temporary_file=$(mktemp)
  awk \
    -v marker="$marker" \
    -v end_marker="$end_marker" \
    -v legacy_marker="$legacy_marker" \
    -v legacy_end_marker="$legacy_end_marker" \
    '$0 == marker || $0 == legacy_marker { skip = 1; next }
     skip && ($0 == end_marker || $0 == legacy_end_marker) { skip = 0; next }
     !skip { print }' \
    "$shell_rc" >"$temporary_file"
  mv -- "$temporary_file" "$shell_rc"

  printf '\n%s\n' "$marker" >>"$shell_rc"
  printf '%s\n' "$loader" >>"$shell_rc"
  printf '%s\n' "$end_marker" >>"$shell_rc"
  printf 'UPDATE  %s\n' "$shell_rc"
  ((change_count += 1))
}

manage_superfile_theme() {
  local config="$target_home/.config/superfile/config.toml"
  local desired_theme_file="$repository_root/superfile/theme"
  local desired_theme
  local temporary_file

  desired_theme=$(<"$desired_theme_file")
  if [[ ! $desired_theme =~ ^[a-zA-Z0-9_-]+$ ]]; then
    printf 'Invalid Superfile theme name in %s\n' "$desired_theme_file" >&2
    exit 1
  fi

  if [[ ! -e $config ]]; then
    if ! command -v spf >/dev/null 2>&1; then
      printf 'SKIP    Superfile is not installed; theme preference was not applied\n'
      return
    fi
    if [[ $mode == check ]]; then
      printf 'MISSING  %s (Superfile will initialize it)\n' "$config"
      ((pending_count += 1))
      return
    fi
    HOME="$target_home" spf pl >/dev/null
  fi

  if [[ ! -f $config ]]; then
    printf 'Refusing to edit a non-file Superfile config path: %s\n' "$config" >&2
    exit 1
  fi

  if grep -Eq -- "^theme[[:space:]]*=[[:space:]]*\"$desired_theme\"[[:space:]]*$" "$config"; then
    printf 'OK      %s uses the %s theme\n' "$config" "$desired_theme"
    return
  fi

  if [[ $mode == check ]]; then
    printf 'UPDATE  %s to use the %s theme\n' "$config" "$desired_theme"
    ((pending_count += 1))
    return
  fi

  back_up_file_copy "$config"
  temporary_file=$(mktemp)
  awk -v desired_theme="$desired_theme" '
    BEGIN { updated = 0 }
    !updated && /^theme[[:space:]]*=/ {
      printf "theme = \"%s\"\n", desired_theme
      updated = 1
      next
    }
    { print }
    END { if (!updated) exit 42 }
  ' "$config" >"$temporary_file" || {
    rm -f -- "$temporary_file"
    printf 'No theme setting found in Superfile config: %s\n' "$config" >&2
    exit 1
  }
  mv -- "$temporary_file" "$config"
  printf 'UPDATE  %s uses the %s theme\n' "$config" "$desired_theme"
  ((change_count += 1))
}

manage_link "$repository_root/tmux/tmux.conf" "$target_home/.config/tmux/tmux.conf"
manage_link "$repository_root/tmux/git-status.sh" "$target_home/.config/tmux/git-status.sh"
manage_link "$repository_root/nvim" "$target_home/.config/nvim"
manage_link "$repository_root/shell/aliases/git.sh" "$target_home/.config/shell/aliases/git.sh"
manage_link "$repository_root/shell/init.sh" "$target_home/.config/shell/init.sh"
manage_link "$repository_root/starship/starship.toml" "$target_home/.config/starship.toml"
manage_superfile_theme

if [[ $profile == workstation ]]; then
  manage_link "$repository_root/alacritty/alacritty.toml" "$target_home/.config/alacritty/alacritty.toml"
  manage_link "$repository_root/alacritty/themes/gruvbox_dark.toml" \
    "$target_home/.config/alacritty/themes/gruvbox_dark.toml"
fi

manage_shell_loader

if [[ $mode == check ]]; then
  if ((pending_count > 0 || conflict_count > 0)); then
    printf '\nCheck complete: %d missing and %d conflicting item(s). No changes made.\n' \
      "$pending_count" "$conflict_count"
    exit 2
  fi
  printf '\nCheck complete: dotfiles are installed for the %s profile.\n' "$profile"
  exit 0
fi

printf '\nApply complete: %d change(s).\n' "$change_count"
if [[ -n $backup_root ]]; then
  printf 'Backups: %s\n' "$backup_root"
fi
