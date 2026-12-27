#!/bin/sh
# Screen recorder: "toggle" [full] starts or stops; no argument prints the state for Waybar
if [ "$1" = toggle ]; then
  if pkill -INT -x wf-recorder; then
    notify-send 'Recording saved' 'In Videos/Recordings'
  elif ! command -v wf-recorder >/dev/null; then
    notify-send 'Screen recorder' 'Install it first: sudo pacman -S wf-recorder'
  else
    dir="$HOME/Videos/Recordings"; mkdir -p "$dir"
    file="$dir/$(date +%Y-%m-%d_%H-%M-%S).mp4"
    if [ "$2" = full ]; then
      setsid -f wf-recorder -f "$file" >/dev/null 2>&1
    else
      region=$(slurp) || exit 0
      setsid -f wf-recorder -g "$region" -f "$file" >/dev/null 2>&1
    fi
    sleep 0.5
  fi
  pkill -RTMIN+9 -x waybar
  exit
fi
if pgrep -x wf-recorder >/dev/null; then
  echo '{"text":"󰓛  REC","tooltip":"Recording. Click to stop","class":"on"}'
else
  echo '{"text":"󰑋","tooltip":"Record screen: click for area, right-click for full screen (no sound)","class":"off"}'
fi
