#!/bin/sh
# VPN state for Waybar
name=$(nmcli -t -f TYPE,NAME connection show --active | awk -F: '$1=="vpn" || $1=="wireguard" {print $2; exit}')
if [ -z "$name" ] && ip link show proton0 >/dev/null 2>&1; then name='Proton VPN'; fi
if [ -n "$name" ]; then
  printf '{"text":"󰦝  VPN","tooltip":"Connected: %s","class":"on"}\n' "$name"
else
  echo '{"text":"󰦞  VPN","tooltip":"VPN off. Click to open Proton VPN","class":"off"}'
fi
