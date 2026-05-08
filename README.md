# Dotfiles (zsh + Oh My Zsh)

This repository manages a portable `zsh` setup with Oh My Zsh, with optional support for `zplug` and `nvm`.

## Linux exceptions (current environment)

These notes are based on a Linux host (`linux 6.17.0-23-generic`):

- Use Linux package managers (`apt`, `dnf`, `pacman`) for `zsh`, `git`, and `curl`; do not assume Homebrew is available.
- The macOS Cursor app path (`/Applications/Cursor.app/Contents/Resources/app/bin`) is not expected to exist on Linux.
- The Homebrew path (`/opt/homebrew/bin`) is typically absent on Linux and should be added only if present.
- `nvm` should primarily load from `$HOME/.nvm/nvm.sh`; Homebrew-based `nvm` paths are optional and usually macOS-specific.
- `zplug` must be optional: if `~/.zplug/init.zsh` is missing, shell startup should continue without errors.

## Bootstrap script

Run:

`./scripts/bootstrap-zsh.sh`

What it does:

- Verifies required commands (`zsh`, `git`, `curl`) exist.
- Ensures Oh My Zsh exists (installs it if missing).
- Backs up existing `~/.zshrc` and symlinks it to this repo's `.zshrc`.
- Optionally installs `zplug` if requested via `INSTALL_ZPLUG=1`.
- Prints distro-specific hints when required packages are missing.

Examples:

- Normal setup: `./scripts/bootstrap-zsh.sh`
- Setup and install zplug: `INSTALL_ZPLUG=1 ./scripts/bootstrap-zsh.sh`

