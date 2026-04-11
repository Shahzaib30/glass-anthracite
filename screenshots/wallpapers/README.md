# Wallpaper Pack Instructions

## Download and Prepare

1. Download your wallpaper ZIP pack.
2. Extract the ZIP file.
3. Copy all extracted wallpaper files into this folder:
   - `~/Pictures/Wallpapers`

Example:

```bash
mkdir -p ~/Pictures/Wallpapers
unzip ~/Downloads/your-wallpapers.zip -d ~/Pictures/Wallpapers
```

## Use With Wallpaper Rotator

After wallpapers are in `~/Pictures/Wallpapers`, run:

```bash
./scripts/wallpaper_rotator.sh
```

You can also pass a custom directory:

```bash
./scripts/wallpaper_rotator.sh ~/Pictures/Wallpapers
```

The script randomly rotates wallpapers every 10 minutes by default.
