#!/bin/sh
if ! command -v checkupdates >/dev/null; then
  echo '{"text":"󰏗  ?","tooltip":"Needs pacman-contrib"}'; exit
fi
list=$(checkupdates 2>/dev/null)
n=$(printf '%s' "$list" | grep -c .)
tip=$(printf '%s' "$list" | head -20 | sed ':a;N;$!ba;s/\n/\\n/g')
printf '{"text":"󰏗  %s","tooltip":"%s"}\n' "$n" "${tip:-System is up to date}"
