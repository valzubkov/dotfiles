# Shell

Portable shell initialization, aliases, functions, and environment defaults
live here. This includes the reusable parts of files such as `.bashrc` without
replacing the complete machine-owned file.

Secrets, machine-local paths, and automatically generated shell state must
remain external.

Command-specific shell shortcuts live under `aliases/`. For example,
`aliases/git.sh` contains Git command aliases sourced by the interactive shell.
`init.sh` loads those aliases and initializes Starship when it is installed.
