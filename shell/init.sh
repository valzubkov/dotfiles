# Shared interactive Bash setup managed by the dotfiles repository.

if [ -r "$HOME/.config/shell/aliases/git.sh" ]; then
  . "$HOME/.config/shell/aliases/git.sh"
fi

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init bash)"
fi

