#!/bin/bash

# Dotfiles setup script
# This script sets up the dotfiles repository and installs required packages

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored messages
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    print_error "Please do not run this script as root"
    exit 1
fi

DOTFILES_DIR="$HOME/.dotfiles"

# Clone or pull the repo
print_info "Setting up dotfiles repository..."
if [ ! -d "$DOTFILES_DIR" ]; then
    print_info "Cloning dotfiles repository..."
    git clone --recurse-submodules https://github.com/Lexiphea/lexiphea-dotfiles "$DOTFILES_DIR"
else
    print_info "Updating dotfiles repository..."
    cd "$DOTFILES_DIR" && git pull --recurse-submodules
fi

# Install required packages
if [ -f "$DOTFILES_DIR/install-packages.sh" ]; then
    print_info "Installing required packages..."
    bash "$DOTFILES_DIR/install-packages.sh"
else
    print_warn "install-packages.sh not found, skipping package installation"
fi

# Symlink $1 to $2, moving any existing non-symlink to $2.bak
link() {
    if [ -e "$2" ] && [ ! -L "$2" ]; then
        print_warn "Backing up $2 to $2.bak"
        mv "$2" "$2.bak"
    fi
    ln -sfn "$1" "$2"
}

print_info "Linking configs into ~/.config..."
for dir in caelestia cava fastfetch fish gtk-3.0 gtk-4.0 hypr kitty yazi; do
    link "$DOTFILES_DIR/$dir" "$HOME/.config/$dir"
done

mkdir -p "$HOME/.config/quickshell" "$HOME/.config/xdg-desktop-portal" "$HOME/.config/systemd/user"
link "$DOTFILES_DIR/caelestia-shell" "$HOME/.config/quickshell/caelestia"
link "$DOTFILES_DIR/xdg-desktop-portal/hyprland-portals.conf" "$HOME/.config/xdg-desktop-portal/hyprland-portals.conf"
for unit in "$DOTFILES_DIR"/systemd/user/*; do
    link "$unit" "$HOME/.config/systemd/user/$(basename "$unit")"
done

# The binary reads its templates from caelestia-cli/src/caelestia/data, so it stays in the repo
print_info "Installing the caelestia CLI..."
# From rs/, so Cargo reads rs/.cargo/config.toml
(cd "$DOTFILES_DIR/caelestia-cli/rs" && cargo static)
mkdir -p "$HOME/.local/bin"
link "$DOTFILES_DIR/caelestia-cli/rs/target/release/caelestia" "$HOME/.local/bin/caelestia"
# Rebuild the binary whenever a pull changes caelestia-cli/rs
link "$DOTFILES_DIR/caelestia-cli/rs/post-merge" "$DOTFILES_DIR/.git/hooks/post-merge"

print_info "Enabling system services..."
sudo systemctl enable --now NetworkManager.service tailscaled.service input-remapper.service
# ratbagd only starts on D-Bus demand and exits after 20 min idle; keep it running from boot
sudo mkdir -p /etc/systemd/system/ratbagd.service.d
printf '[Service]\nRestart=always\n' | sudo tee /etc/systemd/system/ratbagd.service.d/keep-running.conf > /dev/null
sudo systemctl daemon-reload
sudo systemctl add-wants multi-user.target ratbagd.service
sudo systemctl restart ratbagd.service

print_info "Enabling user services..."
systemctl --user daemon-reload
systemctl --user enable caelestia-shell.service openrgb-apply-profile.service tailscale-systray.service hex.service hex-mute-others.service hyprpolkitagent.service

print_info "Dotfiles setup completed!"
print_info "Reload Hyprland with: hyprctl reload"
