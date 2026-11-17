# tmux

Shared tmux configuration, key bindings, plugins, and appearance will live
here, with small platform-specific differences kept under `platform/`.

The tracked configuration is based on the current Ubuntu setup. It replaces an
unavailable Omarchy-specific keybinding helper with `tmux list-keys -N` and
bundles the missing `git-status.sh` status-bar helper.

It expects a modern tmux release plus Bash and `less`. The dotfiles installer
will link both files into `~/.config/tmux/` without storing session state.
