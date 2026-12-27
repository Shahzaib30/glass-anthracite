#!/usr/bin/env bash
# Install packages and copy the configs into your home folder.
# Anything that would be overwritten is backed up first.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
backup="$HOME/.cache/glass-anthracite-backups/$(date +%Y%m%d-%H%M%S)"
dry=false
packages=true
loginscreen=false

for arg in "$@"; do
  case $arg in
    --dry-run) dry=true ;;
    --skip-packages) packages=false ;;
    --sddm) loginscreen=true ;;
    *) echo "Usage: ./install.sh [--dry-run] [--skip-packages] [--sddm]"; exit 1 ;;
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

# file <file in local/> <destination>: fills in your home folder
file() {
  if [ -e "$2" ]; then
    run mkdir -p "$backup/$(dirname "${2#"$HOME"/}")"
    run cp -a "$2" "$backup/${2#"$HOME"/}"
  fi
  if $dry; then
    echo "would write: $2"
  else
    mkdir -p "$(dirname "$2")"
    sed "s#@HOME@#$HOME#g" "$1" > "$2"
  fi
}
file "$root/local/nvim-ghostty.desktop" "$HOME/.local/share/applications/nvim-ghostty.desktop"
file "$root/local/org.freedesktop.FileManager1.service" "$HOME/.local/share/dbus-1/services/org.freedesktop.FileManager1.service"

# dark glass theme for GTK apps, without window buttons
run gsettings set org.gnome.desktop.interface gtk-theme Glass-Anthracite
run gsettings set org.gnome.desktop.interface color-scheme prefer-dark
run gsettings set org.gnome.desktop.wm.preferences button-layout ':'

# default apps
run xdg-mime default thunar.desktop inode/directory
run xdg-mime default nvim-ghostty.desktop text/plain text/markdown text/x-python application/x-shellscript application/json
run xdg-mime default imv-dir.desktop image/png image/jpeg image/gif image/webp
run xdg-mime default vlc.desktop video/mp4 video/x-matroska video/webm audio/mpeg
run xdg-mime default xarchiver.desktop application/zip application/x-tar application/x-compressed-tar application/x-7z-compressed

# login screen (needs sudo); uses your current wallpaper as the background
if $loginscreen; then
  theme=/usr/share/sddm/themes/glass-anthracite
  run sudo mkdir -p "$theme" /etc/sddm.conf.d
  run sudo cp "$root"/themes/sddm/glass-anthracite/{Main.qml,metadata.desktop,theme.conf} "$theme/"
  wallpaper=$(sed -n 's/^ *path *= *//p' "$HOME/.config/hypr/hyprpaper.conf" 2>/dev/null | head -1)
  if [ -f "$wallpaper" ]; then
    run sudo magick "$wallpaper" -resize '1920x1080^' -gravity center -extent 1920x1080 "$theme/background.jpg"
  fi
  if $dry; then
    echo "would set the SDDM theme to glass-anthracite and enable SDDM"
  else
    printf '[Theme]\nCurrent=glass-anthracite\n' | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null
    sudo systemctl enable --force sddm
  fi
fi

echo "Done. Log out and choose Hyprland at the login screen."
