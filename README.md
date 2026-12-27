# Glass Anthracite

My Arch Linux desktop: Hyprland with blurred dark glass, built for daily development. No GNOME needed.

![Desktop](screenshots/desktop.jpg)

## VS Code, Chrome and shell

The matching VS Code theme, Chrome theme and zsh colors are in
[glass-anthracite-vscode](https://github.com/Shahzaib30/glass-anthracite-vscode).

## Login screen

![Login screen](screenshots/login.jpg)

| Terminal and Neovim | Files |
|---|---|
| ![Terminal and Neovim](screenshots/terminal-neovim.jpg) | ![Thunar](screenshots/files.jpg) |

| App launcher | Wallpaper picker |
|---|---|
| ![Launcher](screenshots/launcher.jpg) | ![Wallpaper picker](screenshots/wallpaper-picker.jpg) |

## What's inside

| Part | Tool | Config |
|---|---|---|
| Window manager | Hyprland (Lua config) | `config/hypr` |
| Top bar | Waybar | `config/waybar` |
| Menus and launcher | fuzzel | `config/fuzzel` |
| Notifications and volume/brightness bar | mako | `config/mako` |
| Terminal | Ghostty | `config/ghostty` |
| Editor | Neovim (LazyVim with Claude Code) | `config/nvim` |
| File manager | Thunar | `themes/Glass-Anthracite` |
| GTK apps (Thunar, BleachBit, xarchiver) | Glass Anthracite theme | `themes/Glass-Anthracite` |
| Login screen | SDDM | `themes/sddm/glass-anthracite` |
| Apps | imv, VLC, xarchiver, Neovim for text | `local` |

Also: hyprlock, hypridle, hyprpaper, clipboard history, screenshots, screen recording,
night light, and Wi-Fi, Bluetooth and power menus.

## Install

For Arch Linux with Hyprland 0.55 or newer.

```bash
git clone https://github.com/Shahzaib30/glass-anthracite.git
cd glass-anthracite
./install.sh --dry-run   # see what would change
./install.sh             # packages and configs
./install.sh --sddm      # also set up the login screen
```

Files that would be overwritten are first copied to `~/.cache/glass-anthracite-backups/`.
Use `--skip-packages` to copy only the configs.

### Not installed for you

- **Icons:** I use Hatter-Slate. Install it in `~/.icons`, then run
  `gsettings set org.gnome.desktop.interface icon-theme Hatter-Slate`.
- **Wallpapers:** see [wallpapers/README.md](wallpapers/README.md).
- **Apps with shortcuts:** Chrome, VS Code, Notion and BleachBit.
- **Optional:** Docker (container count in the bar), Proton VPN, Claude Code (used by Neovim).

## Keys

| Keys | Action |
|---|---|
| `Super+Q` | Terminal |
| `Super+R` | App launcher |
| `Super+E` | Files |
| `Super+B` / `D` / `N` | Chrome / VS Code / Notion |
| `Super+Shift+B` | BleachBit |
| `Super+C` | Close window |
| `Super+V` | Maximize window |
| `Super+Shift+F` | Float or tile window |
| `Super+1`..`0` | Switch workspace |
| `Super+Shift+1`..`0` | Move window to a workspace |
| `Super+L` | Lock |
| `Super+W` | Choose wallpaper |
| `Super+Shift+V` | Clipboard history |
| `Print` / `Shift+Print` | Screenshot of an area / full screen |

## Notes

- The monitor scale is 1. Change it at the top of `config/hypr/hyprland.lua` if things look too small.
- The weather module asks wttr.in, which guesses your location from your IP address.
- Ghostty only blurs below its own bars, so it runs without a title bar in Hyprland.
