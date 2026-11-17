# Dotfiles scripts

`install.sh` safely links the tracked configuration into a home directory and
applies the tracked Superfile theme preference when Superfile is installed.

Check the Ubuntu/server profile without changing anything:

```bash
bash scripts/install.sh --check --profile server
```

Apply it only after reviewing the check output:

```bash
bash scripts/install.sh --apply --profile server
```

The workstation profile also links Alacritty:

```bash
bash scripts/install.sh --check --profile workstation
```

The default shell startup file is `~/.bashrc`. A different file can be selected
explicitly, which is useful for a macOS login shell:

```bash
bash scripts/install.sh --check --profile workstation \
  --shell-rc "$HOME/.bash_profile"
```

Check mode never writes. Apply mode moves conflicting targets into a timestamped
directory under `~/.local/state/dotfiles/backups/`, creates absolute symbolic
links, and adds one marked, idempotent alias-loader block to the selected shell
startup file. It also preserves Superfile's generated defaults while updating
only its theme setting, after first backing up its configuration. It never
copies credentials between machines.
