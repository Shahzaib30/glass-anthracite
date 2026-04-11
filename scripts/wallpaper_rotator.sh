#!/usr/bin/env bash
set -euo pipefail

WALLPAPER_DIR="${1:-$HOME/Pictures/Wallpapers}"
INTERVAL_SECONDS="${INTERVAL_SECONDS:-600}"
TRANSITION_TYPE="${TRANSITION_TYPE:-random}"
TRANSITION_DURATION="${TRANSITION_DURATION:-2}"

if ! command -v swww >/dev/null 2>&1 || ! command -v swww-daemon >/dev/null 2>&1; then
  echo "swww is required. Install it first: sudo pacman -S swww"
  exit 1
fi

if [ ! -d "$WALLPAPER_DIR" ]; then
  echo "Wallpaper directory not found: $WALLPAPER_DIR"
  exit 1
fi

if ! pgrep -x swww-daemon >/dev/null 2>&1; then
  swww-daemon >/dev/null 2>&1 &
  sleep 1
fi

while true; do
  wallpaper="$(find "$WALLPAPER_DIR" -type f | shuf -n 1)"
  if [ -n "$wallpaper" ]; then
    swww img "$wallpaper" --transition-type "$TRANSITION_TYPE" --transition-duration "$TRANSITION_DURATION"
  fi
  sleep "$INTERVAL_SECONDS"
done
