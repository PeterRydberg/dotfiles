#!/bin/sh
set -eu
echo "Installing Ghostty..."

if command -v ghostty >/dev/null 2>&1; then
  echo "Ghostty is already installed."
  exit 0
fi

ensure_snap() {
  if command -v snap >/dev/null 2>&1; then
    return 0
  fi
  echo "Snap not found. Attempting to install snapd..."
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update || true
    sudo apt-get install -y snapd || return 1
    sudo systemctl enable --now snapd.socket || true
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y snapd || return 1
    sudo systemctl enable --now snapd.socket || true
    # Fedora requires a symlink for classic snaps
    sudo ln -sfn /var/lib/snapd/snap /snap || true
  else
    return 1
  fi
  # Wait until a freshly installed snapd is ready
  sudo snap wait system seed.loaded || true
}

install_snap() {
  ensure_snap && sudo snap install ghostty --classic
}

install_ghostty() {
  case "$(uname)" in
    Darwin)
      command -v brew >/dev/null 2>&1 && brew install --cask ghostty
      ;;
    Linux)
      if command -v pacman >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm ghostty
      elif command -v apk >/dev/null 2>&1; then
        sudo apk add ghostty
      elif command -v eopkg >/dev/null 2>&1; then
        sudo eopkg install ghostty
      elif command -v apt-get >/dev/null 2>&1; then
        # Snap first (newer version), apt as fallback (Ubuntu 26.04+)
        install_snap || { sudo apt-get update && sudo apt-get install -y ghostty; }
      else
        # dnf and everything else: Snap
        install_snap
      fi
      ;;
    *)
      return 1
      ;;
  esac
}

if install_ghostty; then
  echo "Ghostty installation complete."
else
  echo "Warning: Could not install Ghostty automatically."
  echo "Please install it manually: https://ghostty.org/docs/install/binary"
fi
