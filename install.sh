#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_SUFFIX="bak.$(date +%Y%m%d-%H%M%S)"

REPO_PKGS=(
    # Fonts
    inter-font
    ttf-jetbrains-mono-nerd

    # Editors & Terminal Tools
    kitty
    neovim
    yazi
    zed

    # Apps & Utilities
    discord
    gnome-clocks
    gnome-calculator
    foliate
    freedownloadmanager
    mission-center
    showtime
)

AUR_PKGS=(
    mpv-modernz
    spotify
    audiorelay
    papirus-folders-git
    helium-browser-bin
)

echo "==> Installing repository packages..."
sudo pacman -S --needed "${REPO_PKGS[@]}"

# Ensure yay is installed (pacman on CachyOS, or build from AUR on vanilla Arch)
if ! command -v yay >/dev/null 2>&1; then
    echo "--> Installing yay..."
    if pacman -Si yay >/dev/null 2>&1; then
        sudo pacman -S --needed yay
    else
        sudo pacman -S --needed git base-devel
        tmp_yay="$(mktemp -d)"
        git clone https://aur.archlinux.org/yay.git "$tmp_yay/yay"
        (cd "$tmp_yay/yay" && makepkg -si --noconfirm)
        rm -rf "$tmp_yay"
    fi
fi

echo "==> Installing AUR packages..."
yay -S --needed "${AUR_PKGS[@]}"

echo ""
echo "==> Restoring Niri & Desktop Configs..."

mkdir -p "$HOME/.config"

# Restore ~/.config directories
for dir in "$SCRIPT_DIR/config"/*; do
    name="$(basename "$dir")"
    target="$HOME/.config/$name"
    if [ -e "$target" ]; then
        echo "  Backing up existing ~/.config/$name -> ~/.config/$name.$BACKUP_SUFFIX"
        mv "$target" "$target.$BACKUP_SUFFIX"
    fi
    cp -a "$dir" "$target"
    echo "  Installed ~/.config/$name"
done

# Restore ~/ items (.icons, noctalia-sddm-sync, windows-screen-lockscreen-sddm, install-win11-sddm.sh)
for item in "$SCRIPT_DIR/home"/.* "$SCRIPT_DIR/home"/*; do
    name="$(basename "$item")"
    [[ "$name" == "." || "$name" == ".." ]] && continue
    target="$HOME/$name"
    if [ -e "$target" ]; then
        echo "  Backing up existing ~/$name -> ~/$name.$BACKUP_SUFFIX"
        mv "$target" "$target.$BACKUP_SUFFIX"
    fi
    cp -a "$item" "$target"
    echo "  Installed ~/$name"
done

chmod +x "$HOME/install-win11-sddm.sh" 2>/dev/null || true

# Restore ~/Pictures/Wallpapers
if [ -d "$SCRIPT_DIR/wallpapers" ]; then
    mkdir -p "$HOME/Pictures"
    target="$HOME/Pictures/Wallpapers"
    if [ -e "$target" ]; then
        echo "  Backing up existing ~/Pictures/Wallpapers -> ~/Pictures/Wallpapers.$BACKUP_SUFFIX"
        mv "$target" "$target.$BACKUP_SUFFIX"
    fi
    cp -a "$SCRIPT_DIR/wallpapers" "$target"
    echo "  Installed ~/Pictures/Wallpapers"
fi

# Restore ~/.local/bin scripts
mkdir -p "$HOME/.local/bin"
for bin in "$SCRIPT_DIR/local-bin"/*; do
    name="$(basename "$bin")"
    cp -a "$bin" "$HOME/.local/bin/$name"
    chmod +x "$HOME/.local/bin/$name"
    echo "  Installed ~/.local/bin/$name"
done

# Restore user systemd services
mkdir -p "$HOME/.config/systemd/user"
for unit in "$SCRIPT_DIR/systemd-user"/*; do
    name="$(basename "$unit")"
    cp -a "$unit" "$HOME/.config/systemd/user/$name"
    echo "  Installed ~/.config/systemd/user/$name"
done

if command -v systemctl >/dev/null 2>&1; then
    systemctl --user daemon-reload
    systemctl --user enable --now sync-noctalia-sddm.service 2>/dev/null || true
    echo "  Enabled sync-noctalia-sddm.service"
fi

if [ -x "$HOME/install-win11-sddm.sh" ]; then
    echo ""
    echo "==> Applying Win11 SDDM lockscreen setup..."
    "$HOME/install-win11-sddm.sh"
fi

echo ""
echo "==> Done! All packages installed, configs restored, and SDDM lockscreen applied."
