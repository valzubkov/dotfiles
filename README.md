# Dotfiles

Reusable personal configuration for Ubuntu and macOS.

## Repository boundaries

```text
git/       Git preferences and aliases
shell/     Bash, Zsh, aliases, functions, and prompt configuration
starship/  Cross-platform Gruvbox prompt configuration
tmux/      tmux configuration
nvim/      Neovim and LazyVim configuration
alacritty/ Cross-platform terminal configuration
codex/     Non-secret Codex configuration and instructions
scripts/   Installation and linking helpers
platform/  Small Linux- and macOS-specific additions
```

Shared configuration should remain portable where practical. Platform-specific
behavior belongs under `platform/linux` or `platform/macos` rather than being
scattered through shared files.

This repository must not contain SSH private keys, GitHub authentication,
Codex authentication, API keys, tokens, or machine-specific secret files.

## Installation

The installer defaults to a read-only check and supports two profiles:

- `server`: tmux, Neovim, Starship, and shell setup
- `workstation`: the server profile plus Alacritty

```bash
bash scripts/install.sh --check --profile server
```

See `scripts/README.md` before using `--apply`. Existing configuration is never
silently overwritten; apply mode creates recoverable backups first.

## Current status

The repository is being bootstrapped. The initial scaffold does not alter the
current home directory or link any files.
