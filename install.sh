#!/usr/bin/env bash
set -euo pipefail

# Set up a fresh Bluefin (Fedora Atomic) machine.
#
# The system image is read-only: system packages come with the image, CLI
# tools come from Homebrew, GUI apps from Flatpak. Docker and VS Code come
# with the developer image (bluefin-dx), see the README.

info() { echo "[INFO] $*"; }
success() { echo "[OK]   $*"; }
skip() { echo "[SKIP] $*"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- Homebrew (preinstalled on Bluefin) ---
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"

# --- Homebrew packages ---
info "Installing homebrew packages..."
while read -r pkg; do
  # skip blank lines and comments
  [ -z "$pkg" ] && continue
  case "$pkg" in \#*) continue ;; esac

  if brew list "$pkg" &>/dev/null; then
    skip "$pkg already installed"
  else
    info "Installing $pkg..."
    brew install -y "$pkg"
    success "$pkg installed"
  fi
done <"$SCRIPT_DIR/brew-packages.txt"
success "homebrew packages installed"

# --- Python (uv) ---
if command -v uv &>/dev/null; then
  skip "uv already installed"
else
  info "Installing uv..."
  curl -LsSf https://astral.sh/uv/install.sh | sh
  success "uv installed"
fi

# --- Rust (rustup) ---
if command -v rustup &>/dev/null; then
  skip "rustup already installed"
else
  info "Installing rust..."
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
  success "rust installed"
fi

# --- Node.js (nvm) ---
if [ -d "$HOME/.nvm" ]; then
  skip "nvm already installed"
else
  info "Installing nvm..."
  curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.5/install.sh | bash
  success "nvm installed"
fi

# shellcheck source=/dev/null
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"

if command -v node &>/dev/null; then
  skip "node already installed ($(node --version))"
else
  info "Installing latest Node.js..."
  nvm install node
  success "latest Node.js installed"
fi

# --- Claude Code ---
if command -v claude &>/dev/null; then
  skip "claude already installed"
else
  info "Installing Claude Code..."
  curl -fsSL https://claude.ai/install.sh | bash
  success "Claude Code installed"
fi

# --- Open Code ---
if command -v opencode &>/dev/null; then
  skip "opencode already installed"
else
  info "Installing opencode..."
  curl -fsSL https://opencode.ai/install | bash
  success "opencode installed"
fi

echo ""

success "All done! See the README to link the dotfiles, then restart your shell."
