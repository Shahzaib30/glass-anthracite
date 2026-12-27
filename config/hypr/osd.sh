#!/bin/sh
# Volume and brightness keys, with an on-screen bar (drawn by mako)
show() { # title value
  notify-send -a osd -t 1500 -h string:x-canonical-private-synchronous:osd -h "int:value:$2" "$1"
}
volume() {
  set -- $(wpctl get-volume @DEFAULT_AUDIO_SINK@)
  pct=$(awk -v v="$2" 'BEGIN { printf "%d", v * 100 + 0.5 }')
  if [ -n "$3" ]; then show '󰖁  Muted' 0; else show "󰕾  Volume $pct%" "$pct"; fi
}
mic() {
  if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED; then
    notify-send -a osd -t 1500 -h string:x-canonical-private-synchronous:osd '󰍭  Microphone muted'
  else
    notify-send -a osd -t 1500 -h string:x-canonical-private-synchronous:osd '󰍬  Microphone on'
  fi
}
bright() {
  pct=$(brightnessctl -m | cut -d, -f4 | tr -d %)
  show "󰃠  Brightness $pct%" "$pct"
}
case $1 in
  up) wpctl set-mute @DEFAULT_AUDIO_SINK@ 0; wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+; volume ;;
  down) wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-; volume ;;
  mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle; volume ;;
  mic) wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle; mic ;;
  bright-up) brightnessctl -q -e4 -n2 set 5%+; bright ;;
  bright-down) brightnessctl -q -e4 -n2 set 5%-; bright ;;
esac
