#!/bin/sh
# Pick a Wi-Fi network
menu() { fuzzel --dmenu --width 50 --lines 12 --prompt "$1"; }
if [ "$(nmcli radio wifi)" != enabled ]; then
  [ "$(echo 'Turn Wi-Fi on' | menu 'Wi-Fi: ')" ] && nmcli radio wifi on
  exit
fi
list=$(nmcli -t -f IN-USE,SIGNAL,SSID device wifi list --rescan auto |
  awk -F: '{ use=$1; sig=$2; name=substr($0, length(use)+length(sig)+3); gsub(/\\:/, ":", name)
             if (name != "" && !seen[name]++) printf "%s %3s%%  %s\n", (use=="*" ? "●" : " "), sig, name }')
pick=$(printf '%s\nTurn Wi-Fi off\nRescan\n' "$list" | menu 'Wi-Fi: ') || exit
case $pick in
  'Turn Wi-Fi off') nmcli radio wifi off; exit ;;
  Rescan) nmcli device wifi rescan; sleep 2; exec "$0" ;;
esac
ssid=${pick#*%  }
if out=$(nmcli connection up id "$ssid" 2>&1) || out=$(nmcli device wifi connect "$ssid" 2>&1); then
  notify-send "Wi-Fi connected" "$ssid"; exit
fi
pw=$(: | fuzzel --dmenu --password --lines 0 --width 50 --prompt "Password for $ssid: ") || exit
if out=$(printf '%s\n' "$pw" | nmcli --ask device wifi connect "$ssid" 2>&1); then
  notify-send "Wi-Fi connected" "$ssid"
else
  notify-send "Wi-Fi failed" "$ssid"
fi
