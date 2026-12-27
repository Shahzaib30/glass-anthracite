#!/bin/sh
# Running containers for Waybar (JSON output)
if ! names=$(docker ps --format '{{.Names}}' 2>/dev/null); then
  echo '{"text":"off","tooltip":"Docker is not running","class":"off"}'
  exit
fi
n=$(printf '%s' "$names" | grep -c .)
tip=$(printf '%s' "$names" | sed ':a;N;$!ba;s/\n/\\n/g')
printf '{"text":"%s","tooltip":"%s"}\n' "$n" "${tip:-No containers running}"
