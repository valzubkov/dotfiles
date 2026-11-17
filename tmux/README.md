# tmux

Shared tmux configuration, key bindings, plugins, and appearance will live
here, with small platform-specific differences kept under `platform/`.

The tracked configuration is based on the current Ubuntu setup. It replaces an
unavailable Omarchy-specific keybinding helper with `tmux list-keys -N` and
bundles `git-status.sh`, which shows the active branch plus net added and
removed line totals in the status bar.

It expects a modern tmux release plus Bash and `less`. The dotfiles installer
will link both files into `~/.config/tmux/` without storing session state.
