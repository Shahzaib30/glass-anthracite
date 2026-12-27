#!/bin/sh
# "area" (default) or "full": saves to Pictures/Screenshots and copies to the clipboard
dir="$HOME/Pictures/Screenshots"; mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
if [ "$1" = full ]; then
  grim "$file" || exit
else
  region=$(slurp) || exit 0
  grim -g "$region" "$file" || exit
fi
wl-copy --type image/png < "$file"
notify-send -i "$file" 'Screenshot saved and copied' "${file##*/}"
