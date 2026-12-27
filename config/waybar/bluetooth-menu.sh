#!/bin/sh
# Turn Bluetooth on/off, connect and pair devices
menu() { fuzzel --dmenu --width 50 --lines 12 --prompt 'Bluetooth: '; }
if ! bluetoothctl show | grep -q 'Powered: yes'; then
  [ "$(echo 'Turn Bluetooth on' | menu)" ] || exit
  rfkill unblock bluetooth 2>/dev/null
  bluetoothctl power on >/dev/null; sleep 1; exec "$0"
fi
list=$(bluetoothctl devices | while read -r _ mac name; do
  if bluetoothctl info "$mac" | grep -q 'Connected: yes'; then m='●'; else m=' '; fi
  printf '%s %s  [%s]\n' "$m" "$name" "$mac"
done)
pick=$(printf '%s\nSearch for new devices\nTurn Bluetooth off\n' "$list" | sed '/^$/d' | menu) || exit
case $pick in
  'Turn Bluetooth off') bluetoothctl power off; exit ;;
  'Search for new devices')
    notify-send 'Bluetooth' 'Searching for 10 seconds. Put the device in pairing mode.'
    bluetoothctl --timeout 10 scan on >/dev/null; exec "$0" ;;
esac
mac=${pick##*[}; mac=${mac%]}; name=${pick#??}; name=${name%  [*}
if bluetoothctl info "$mac" | grep -q 'Connected: yes'; then
  bluetoothctl disconnect "$mac" >/dev/null && notify-send 'Disconnected' "$name"
  exit
fi
bluetoothctl info "$mac" | grep -q 'Paired: yes' || { bluetoothctl pair "$mac" >/dev/null; bluetoothctl trust "$mac" >/dev/null; }
if bluetoothctl connect "$mac" >/dev/null; then notify-send 'Connected' "$name"; else notify-send 'Could not connect' "$name"; fi
