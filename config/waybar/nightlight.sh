#!/bin/sh
if [ "$1" = toggle ]; then
  if ! command -v hyprsunset >/dev/null; then
    notify-send 'Night light' 'Install it first: sudo pacman -S hyprsunset'
  elif ! pkill -x hyprsunset; then
    setsid -f hyprsunset -t 4000 >/dev/null 2>&1
  fi
  sleep 0.5; pkill -RTMIN+10 -x waybar; exit
fi
if pgrep -x hyprsunset >/dev/null; then
  echo '{"text":"󰖔","tooltip":"Night light on","class":"on"}'
else
  echo '{"text":"󰖙","tooltip":"Night light off","class":"off"}'
fi
