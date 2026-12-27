#!/bin/sh
# wttr.in guesses the location from your internet address
w=$(curl -sf --max-time 8 'https://wttr.in/?format=%c|%t|%C|%l&m')
case $w in
  *\|*\|*) ;;
  *) echo '{"text":"","tooltip":"Weather unavailable"}'; exit ;;
esac
IFS='|' read -r icon temp cond place <<EOF
$w
EOF
printf '{"text":"%s %s","tooltip":"%s, %s"}\n' "${icon%% *}" "${temp#+}" "$cond" "$place"
