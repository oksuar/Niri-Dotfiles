#!/usr/bin/env bash
set -euo pipefail

DEFAULT_PKGS=(
    alacritty
    fuzzel
    mako
    waybar
    swaybg
    swaylock
)

TO_REMOVE=()
for pkg in "${DEFAULT_PKGS[@]}"; do
    if pacman -Qq "$pkg" >/dev/null 2>&1; then
        TO_REMOVE+=("$pkg")
    fi
done

if [ ${#TO_REMOVE[@]} -eq 0 ]; then
    echo "==> None of the default Niri packages are installed."
    exit 0
fi

echo "==> Removing unnecessary Niri default packages: ${TO_REMOVE[*]}"
sudo pacman -Rns "${TO_REMOVE[@]}"
echo "==> Done!"
