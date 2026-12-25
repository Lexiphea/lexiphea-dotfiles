#!/bin/bash

# Package installation script for Arch Linux
# This script installs packages from pacman and AUR (via yay)

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

PACMAN_PACKAGES=(
    hyprland
    hyprland-qt-support
    hyprpolkitagent
    hyprutils
    hyprcursor
    tesseract
    tesseract-data-eng
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
    kwallet-pam
    xorg-xrandr
    kitty
    zed
    neovim
    wl-clipboard
    direnv
    fastfetch
    playerctl
    openrgb
    tailscale
    swayimg
    okular
    jq
    inotify-tools
    vlc
    mpv
    pavucontrol
    luciole
    steam
    yazi
    timeshift
    btop
    unzip
    bitwarden
    easyeffects
    spotify-launcher
    gamemode
    lib32-gamemode
    nvidia-open-dkms
    lib32-nvidia-utils
    nvidia-utils
    nvidia-settings
    networkmanager
    fish
    ttf-cascadia-code-nerd
    ttf-cascadia-mono-nerd
)

AUR_PACKAGES=(
    hyprscreenshot
    # AUR dependencies of packages/bygones-cli-deps, which makepkg can't install itself
    blood-lang-bin
    libcava
    ttf-rubik-vf
    spicetify-cli
    protontricks
    vesktop-bin
    visual-studio-code-bin
    wtype-git
    zen-browser-bin
    bibata-cursor-theme-bin
    qtengine
    darkly-bin
    zapfast-bin
    hex-bin
)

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

# Update pacman database
print_info "Updating pacman database..."
sudo pacman -Syu

# Install pacman packages
if [ ${#PACMAN_PACKAGES[@]} -gt 0 ]; then
    print_info "Installing pacman packages: ${PACMAN_PACKAGES[*]}"
    sudo pacman -S --needed --noconfirm "${PACMAN_PACKAGES[@]}"
else
    print_warn "No pacman packages to install"
fi

# Check if yay is installed
if ! command -v yay &> /dev/null; then
    print_warn "yay is not installed. Installing yay first..."
    
    # Install yay dependencies
    sudo pacman -S --needed --noconfirm base-devel git
    
    # Clone and install yay
    YAY_DIR="/tmp/yay"
    if [ -d "$YAY_DIR" ]; then
        rm -rf "$YAY_DIR"
    fi
    
    git clone https://aur.archlinux.org/yay.git "$YAY_DIR"
    cd "$YAY_DIR"
    makepkg -si --noconfirm
    cd -
    rm -rf "$YAY_DIR"
    
    print_info "yay installed successfully"
fi

# Install AUR packages
if [ ${#AUR_PACKAGES[@]} -gt 0 ]; then
    print_info "Installing AUR packages: ${AUR_PACKAGES[*]}"
    yay -S --needed --noconfirm "${AUR_PACKAGES[@]}"
else
    print_warn "No AUR packages to install"
fi

# Dependencies of the CLI
print_info "Installing dependency packages..."
# makepkg, since yay -B runs `git reset --hard` on this repo
(cd "$(dirname "$(realpath "$0")")/packages/bygones-cli-deps" && makepkg -si --noconfirm --needed)

# The desktop shell, a private repo, so this needs GitHub access
print_info "Installing bygones-shell..."
SHELL_DIR="$HOME/.dotfiles/bygones-shell"
{ [ -d "$SHELL_DIR" ] || git clone git@github.com:Lexiphea/bygones-shell.git "$SHELL_DIR"; } &&
    (cd "$SHELL_DIR/arch" && makepkg -fsi --noconfirm) ||
    print_warn "Could not install bygones-shell, skipping it"

# The mouse app, a private repo, so this needs GitHub access
if ! pacman -Q mhub > /dev/null 2>&1; then
    print_info "Installing mhub..."
    MHUB_DIR="$HOME/Projects/Personal/mhub"
    { [ -d "$MHUB_DIR" ] || git clone git@github.com:Lexiphea/mhub.git "$MHUB_DIR"; } && "$MHUB_DIR/install.sh" ||
        print_warn "Could not install mhub, skipping it"
fi

print_info "Package installation completed!"

