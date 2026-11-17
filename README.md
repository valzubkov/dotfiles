# Dotfiles

Reusable personal configuration for Ubuntu and macOS.

## Repository boundaries

```text
git/       Git preferences and aliases
shell/     Bash, Zsh, aliases, functions, and prompt configuration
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

## Current status

The repository is being bootstrapped. The initial scaffold does not alter the
current home directory or link any files.
