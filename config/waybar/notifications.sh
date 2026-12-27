#!/bin/sh
# Do-not-disturb state for Waybar; "toggle" switches it
[ "$1" = toggle ] && { makoctl mode -t do-not-disturb >/dev/null; pkill -RTMIN+8 waybar; exit; }
if makoctl mode | grep -q do-not-disturb; then
  echo '{"text":"󰂛","tooltip":"Do not disturb is on","class":"dnd"}'
else
  echo '{"text":"󰂚","tooltip":"Notifications on. Click for do not disturb","class":"on"}'
fi
