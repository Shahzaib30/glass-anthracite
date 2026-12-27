#!/bin/sh
# Pick a wallpaper from ~/Pictures/Wallpapers. "set <file>" applies one directly.
dir="$HOME/Pictures/Wallpapers"; thumbs="$HOME/.cache/wallpaper-thumbs"; conf="$HOME/.config/hypr/hyprpaper.conf"

apply() {
  printf 'splash = false\n\nwallpaper {\n    monitor =\n    path = %s\n    fit_mode = cover\n}\n' "$1" > "$conf"
  if pgrep -x hyprpaper >/dev/null; then
    hyprctl hyprpaper wallpaper ",$1,cover" >/dev/null
  else
    hyprctl dispatch 'hl.dsp.exec_cmd("hyprpaper")' >/dev/null
  fi
}

make_thumbs() {
  mkdir -p "$thumbs"
  for f in "$dir"/*.jpg "$dir"/*.jpeg "$dir"/*.png; do
    [ -f "$f" ] || continue
    t="$thumbs/${f##*/}.png"
    [ -f "$t" ] || magick "$f" -thumbnail 160x90^ -gravity center -extent 160x90 "$t" 2>/dev/null
  done
}

case $1 in
  set) apply "$2"; exit ;;
  thumbs) make_thumbs; exit ;;
esac
make_thumbs
pick=$(for f in "$dir"/*.jpg "$dir"/*.jpeg "$dir"/*.png; do
  [ -f "$f" ] && printf '%s\0icon\037%s\n' "${f##*/}" "$thumbs/${f##*/}.png"
done | fuzzel --dmenu --line-height 54 --lines 12 --width 60 --prompt 'Wallpaper: ') || exit
[ -f "$dir/$pick" ] && apply "$dir/$pick"
