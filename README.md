# arch-ai-setup

Personal Arch Linux setup with reproducible package install, dotfile deployment, and wallpaper automation.

## Features

- Installs packages from packages.txt.
- Deploys dotfiles into ~/.config with backups.
- Supports dry-run mode before real changes.
- Includes wallpaper rotation script for Hyprland/Wayland.
- Includes optional Python AI environment setup.

## Folder structure

arch-ai-setup/
├── README.md
├── install.sh
├── packages.txt
├── requirements.txt
├── dotfiles/
├── scripts/
└── screenshots/

## Setup steps

1. Clone or download this repository.
2. Open terminal in the project root.
3. Make scripts executable.
4. Run dry-run first.
5. Run full install.

Commands:

chmod +x install.sh scripts/*.sh
./install.sh --dry-run
./install.sh

## Wallpaper setup (important)

To make wallpaper rotation work correctly, do this first:

1. Download your wallpaper ZIP file.
2. Extract the ZIP.
3. Copy extracted images into:
	~/Pictures/Wallpapers
4. Start rotator:
	./scripts/wallpaper_rotator.sh

Example:

mkdir -p ~/Pictures/Wallpapers
unzip ~/Downloads/your-wallpaper-pack.zip -d ~/Pictures/Wallpapers
./scripts/wallpaper_rotator.sh

Detailed wallpaper instructions are also available in:
screenshots/wallpapers/README.md

## Package conflict note

If you see a conflict like code vs visual-studio-code-bin, install only one of them.
The installer now auto-skips the conflicting counterpart when possible.

## Screenshots

### Desktop

![Desktop](screenshots/Desktop_1.jpeg)

### Workflow Preview

| Fastfetch | Apps |
|---|---|
| ![Fastfetch](screenshots/fastfetch.jpeg) | ![Apps](screenshots/apps.png) |

| Filesystem | Launcher |
|---|---|
| ![Filesystem](screenshots/FileSystem.png) | ![Wofi](screenshots/wofii.png) |

| Neovim | LazyVim |
|---|---|
| ![LazyVim](screenshots/neovim.png) | ![LazyVim](screenshots/lazyvim.png) |

| VS Code | Spotify |
|---|---|
| ![VSCode](screenshots/VsCode.png) | ![Spotify](screenshots/spotify.png) |

## Notes

- Backups are saved under ~/.cache/arch-ai-setup-backups/<timestamp>/.
- AUR packages use aur: prefix in packages.txt and require yay.
- SDDM theme copy to /usr/share/sddm/themes is manual with sudo.
