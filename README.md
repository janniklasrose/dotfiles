# dotfiles

To get started on Apple Silicon macOS, run the install script ([`_install.sh`](./_install.sh)). It will clone the repository to `~/.dotfiles`, install Oh My Zsh if missing, create symlinks for all dot files, and install the listed Homebrew packages. Homebrew must already be installed. Already installed packages are not upgraded, although new packages may require newer dependencies.

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/janniklasrose/dotfiles/HEAD/_install.sh)"
```
