#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_ZSHRC="$HOME/.zshrc"
SOURCE_ZSHRC="$REPO_DIR/.zshrc"

log() {
  printf '[bootstrap-zsh] %s\n' "$*"
}

detect_distro() {
  if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    source /etc/os-release
    printf '%s' "${ID:-linux}"
  else
    printf 'linux'
  fi
}

print_install_hint() {
  local distro="$1"
  case "$distro" in
    ubuntu|debian|pop|linuxmint)
      log "Install dependencies: sudo apt update && sudo apt install -y zsh git curl"
      ;;
    fedora|rhel|centos)
      log "Install dependencies: sudo dnf install -y zsh git curl"
      ;;
    arch|manjaro)
      log "Install dependencies: sudo pacman -S --needed zsh git curl"
      ;;
    *)
      log "Install dependencies with your package manager: zsh git curl"
      ;;
  esac
}

check_cmd() {
  local cmd="$1"
  if ! command -v "$cmd" >/dev/null 2>&1; then
    return 1
  fi
}

ensure_dependencies() {
  local distro="$1"
  local missing=0

  for cmd in zsh git curl; do
    if ! check_cmd "$cmd"; then
      log "Missing required command: $cmd"
      missing=1
    fi
  done

  if [[ "$missing" -eq 1 ]]; then
    print_install_hint "$distro"
    exit 1
  fi
}

ensure_oh_my_zsh() {
  if [[ -d "$HOME/.oh-my-zsh" ]]; then
    log "Oh My Zsh already installed."
    return
  fi

  log "Installing Oh My Zsh..."
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
}

link_zshrc() {
  if [[ ! -f "$SOURCE_ZSHRC" ]]; then
    log "Source .zshrc not found at $SOURCE_ZSHRC"
    exit 1
  fi

  if [[ -e "$TARGET_ZSHRC" && ! -L "$TARGET_ZSHRC" ]]; then
    local backup="$HOME/.zshrc.backup.$(date +%Y%m%d%H%M%S)"
    log "Backing up existing ~/.zshrc to $backup"
    cp "$TARGET_ZSHRC" "$backup"
  fi

  ln -sfn "$SOURCE_ZSHRC" "$TARGET_ZSHRC"
  log "Linked $TARGET_ZSHRC -> $SOURCE_ZSHRC"
}

install_zplug_if_requested() {
  if [[ "${INSTALL_ZPLUG:-0}" != "1" ]]; then
    log "Skipping zplug install (set INSTALL_ZPLUG=1 to enable)."
    return
  fi

  if [[ -d "$HOME/.zplug" ]]; then
    log "zplug already installed."
    return
  fi

  log "Installing zplug..."
  git clone https://github.com/zplug/zplug "$HOME/.zplug"
}

main() {
  local kernel
  kernel="$(uname -s)"

  if [[ "$kernel" != "Linux" && "$kernel" != "Darwin" ]]; then
    log "Unsupported platform: $kernel"
    exit 1
  fi

  local distro
  distro="$(detect_distro)"
  log "Detected platform: $kernel (${distro})"

  ensure_dependencies "$distro"
  ensure_oh_my_zsh
  link_zshrc
  install_zplug_if_requested

  log "Done. Open a new shell or run: source ~/.zshrc"
}

main "$@"
