#!/bin/sh
if ! command -v hyprpicker >/dev/null; then
  notify-send 'Color picker' 'Install it first: sudo pacman -S hyprpicker'; exit
fi
color=$(hyprpicker -a) && [ -n "$color" ] && notify-send 'Color copied' "$color"
