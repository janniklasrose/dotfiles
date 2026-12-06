#!/bin/bash

set -euo pipefail

# The shell configuration currently requires Apple Silicon macOS
if [[ "$(uname -s)" != Darwin || "$(uname -m)" != arm64 ]]; then
  printf 'This installer currently supports Apple Silicon macOS only.\n' >&2
  exit 1
fi

# Destination for this repo - can be overridden
DOTFILES="${DOTFILES:-${HOME}/.dotfiles}"
if [[ "${DOTFILES}" != /* ]]; then
  printf 'DOTFILES must be an absolute path: %s\n' "${DOTFILES}" >&2
  exit 1
fi

# Clone the repository
_clone () {
  local repository="${1}"
  local target="${2}"

  # Require git but should always be present on any system
  if ! command -v git >/dev/null 2>&1; then
    printf 'Git is required to clone %s.\n' "${repository}" >&2
    return 1
  fi

  # Reuse an existing checkout
  if [[ -e "${target}" || -L "${target}" ]]; then
    if [[ "$(git -C "${target}" rev-parse --is-inside-work-tree 2>/dev/null)" != true ]]; then
      printf 'Not a Git checkout: %s\n' "${target}" >&2
      return 1
    fi
    return 0
  fi

  # Clone via ssh (to allow push), falling back to https
  if ! git clone "git@github.com:${repository}.git" "${target}"; then
    printf 'SSH clone failed; trying HTTPS.\n' >&2
    git clone "https://github.com/${repository}.git" "${target}" || return 1
  fi
}
_clone janniklasrose/dotfiles "${DOTFILES}" || exit 1

# Install Oh My Zsh before linking its custom configuration
if [[ ! -f "${HOME}/.oh-my-zsh/oh-my-zsh.sh" ]]; then
  _clone ohmyzsh/ohmyzsh "${HOME}/.oh-my-zsh" || exit 1
fi

# Link all files
_link () {
  # Assign variables and remove trailing / for directories
  local source="${DOTFILES}/${1%/}"
  local target="${2%/}"
  local backup

  # Make sure source exists (internal error)
  if [[ ! -e "${source}" ]]; then
    printf 'Missing source: %s\n' "${source}" >&2
    return 1
  fi

  # Skip if the target is a link and already points at the right source
  if [[ -L "${target}" && "$(readlink "${target}")" == "${source}" ]]; then
    printf 'No-op: %s -> %s\n' "${source}" "${target}" >&2
    return 0
  fi

  # Create target's parent directory if missing
  mkdir -p "$(dirname "${target}")" || return 1

  # Existing targets including links to other sources are backed up
  if [[ -e "${target}" || -L "${target}" ]]; then
    backup="${target}.backup.${RANDOM}"
    if [[ -e "${backup}" || -L "${backup}" ]]; then
      printf 'Backup already exists: %s\n' "${backup}" >&2
      return 1
    fi
    mv -n "${target}" "${backup}" || return 1
    printf 'Backed up %s to %s\n' "${target}" "${backup}" >&2
  fi

  # Linking is now safe
  ln -s "${source}" "${target}"
}
_link codex/AGENTS.md   ~/.codex/AGENTS.md
_link condarc           ~/.condarc
_link config/gh/        ~/.config/gh
_link config/git/       ~/.config/git
_link gitconfig         ~/.gitconfig
_link ssh/config        ~/.ssh/config
_link zprofile          ~/.zprofile
_link zshrc             ~/.zshrc

# Install all homebrew formulae and casks
if ! command -v brew >/dev/null 2>&1; then
  printf 'Homebrew is required to install packages.\n' >&2
  exit 1
fi
# Skip upgrades of installed packages and checks of their dependents
export HOMEBREW_NO_INSTALL_UPGRADE=1
export HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=1
if ! command -v jq >/dev/null 2>&1; then
  printf 'jq is required to read Homebrew package lists.\n' >&2
  exit 1
fi
jq -r '.formulae[]' "${DOTFILES}"/_homebrew/*.json | xargs brew install --formula
jq -r '.casks[]' "${DOTFILES}"/_homebrew/*.json | xargs brew install --cask
