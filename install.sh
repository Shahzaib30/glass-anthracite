#!/usr/bin/env bash
# Install packages and copy the configs into your home folder.
# Anything that would be overwritten is backed up first.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
backup="$HOME/.cache/arch-ai-setup-backups/$(date +%Y%m%d-%H%M%S)"
dry=false
packages=true

for arg in "$@"; do
  case $arg in
    --dry-run) dry=true ;;
    --skip-packages) packages=false ;;
    *) echo "Usage: ./install.sh [--dry-run] [--skip-packages]"; exit 1 ;;
  esac
done

run() {
  if $dry; then echo "would run: $*"; else "$@"; fi
}

# copy <folder in repo> <destination>
copy() {
  if [ -e "$2" ]; then
    run mkdir -p "$backup/$(dirname "${2#"$HOME"/}")"
    run cp -a "$2" "$backup/${2#"$HOME"/}"
  fi
  run mkdir -p "$2"
  run cp -a "$1/." "$2/"
}

if $packages; then
  mapfile -t list < <(grep -vE '^\s*(#|$)' "$root/packages.txt")
  run sudo pacman -S --needed "${list[@]}"
fi

for name in hypr waybar fuzzel mako ghostty nvim; do
  copy "$root/config/$name" "$HOME/.config/$name"
done
copy "$root/themes/Glass-Anthracite" "$HOME/.themes/Glass-Anthracite"

if [ ! -f "$HOME/.config/hypr/hyprpaper.conf" ]; then
  if $dry; then
    echo "would create: ~/.config/hypr/hyprpaper.conf"
  else
    echo 'splash = false' > "$HOME/.config/hypr/hyprpaper.conf"
  fi
fi

echo "Done. Log out and choose Hyprland at the login screen."
