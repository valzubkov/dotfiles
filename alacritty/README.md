# Alacritty

Reusable Alacritty terminal configuration will live here for graphical
workstations such as the local Mac. The Ubuntu server does not need to run
Alacritty in order for this configuration to belong in the shared dotfiles.

Machine-specific font choices or paths can use a local, untracked override if
they cannot be made portable.

## Dependencies

The current configuration expects:

- `JetBrainsMono Nerd Font Mono`
- The bundled `themes/gruvbox_dark.toml` palette to be linked under the
  Alacritty configuration directory

The installation/linking process must provide the font and link the bundled
theme, or report a clear validation error. These are workstation dependencies
and are not required by a headless Ubuntu server.
