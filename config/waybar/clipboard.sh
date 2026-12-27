#!/bin/sh
# Pick an earlier copy, or "clear" to wipe the history
if [ "$1" = clear ]; then
  cliphist wipe && notify-send 'Clipboard history cleared'
  exit
fi
pick=$(cliphist list | fuzzel --dmenu --with-nth 2 --width 60 --lines 12 --prompt 'Copy: ') || exit
[ -n "$pick" ] && printf '%s' "$pick" | cliphist decode | wl-copy
