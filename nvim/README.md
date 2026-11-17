# Neovim and LazyVim

Minimal reusable LazyVim configuration for Ubuntu and macOS.

The configuration enables:

- Gruvbox
- JavaScript and TypeScript language support
- Prettier formatting with format-on-save
- LazyVim's default keymaps and behavior

Codex remains a separate command-line tool and is not integrated into Neovim.

## System dependencies

- A supported Neovim release
- Git, Bash, curl, and a C compiler
- Node.js and npm for JavaScript tooling
- `ripgrep` (`rg`) for text search
- `fd` for file discovery
- A Nerd Font for icons on graphical workstations

Ansible will install the Ubuntu dependencies. Workstation package installation
is platform-specific. Generated caches, plugin downloads, Mason packages, and
local state are not tracked.

`lazy-lock.json` pins Neovim plugin revisions. It should be updated deliberately
with LazyVim's normal update workflow and committed after successful checks.
