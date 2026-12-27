#!/bin/sh
case $(printf 'Lock\nSuspend\nLog out\nRestart\nShut down\n' | fuzzel --dmenu --lines 5 --width 20 --prompt 'Power: ') in
  Lock) loginctl lock-session ;;
  Suspend) systemctl suspend ;;
  'Log out') hyprctl dispatch 'hl.dsp.exit()' ;;
  Restart) systemctl reboot ;;
  'Shut down') systemctl poweroff ;;
esac
