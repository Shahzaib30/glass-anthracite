#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$ROOT_DIR/dotfiles"
PACKAGES_FILE="$ROOT_DIR/packages.txt"
BACKUP_ROOT="${HOME}/.cache/arch-ai-setup-backups"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/$TIMESTAMP"

DRY_RUN=false
SKIP_PACKAGES=false
SKIP_DOTFILES=false
NO_BACKUP=false

usage() {
	cat <<'EOF'
Usage: ./install.sh [options]

Options:
	--dry-run         Print actions only, do not modify system
	--skip-packages   Do not install packages from packages.txt
	--skip-dotfiles   Do not deploy dotfiles
	--no-backup       Do not backup existing files before syncing
	-h, --help        Show this help message

Package file format (packages.txt):
	- Empty lines and lines starting with # are ignored
	- Regular package name: installed with pacman
	- AUR package name: prefix with aur: (requires yay)
EOF
}

log() {
	printf '[arch-ai-setup] %s\n' "$*"
}

run_cmd() {
	if "$DRY_RUN"; then
		log "DRY-RUN: $*"
	else
		"$@"
	fi
}

is_pkg_installed() {
	pacman -Qq "$1" >/dev/null 2>&1
}

backup_if_exists() {
	local target="$1"
	if "$NO_BACKUP" || [ ! -e "$target" ]; then
		return
	fi

	local rel="${target#${HOME}/}"
	local destination="$BACKUP_DIR/$rel"
	run_cmd mkdir -p "$(dirname "$destination")"
	run_cmd rsync -a "$target" "$destination"
}

sync_dir() {
	local source_dir="$1"
	local target_dir="$2"

	run_cmd mkdir -p "$target_dir"
	backup_if_exists "$target_dir"
	run_cmd rsync -a "$source_dir/" "$target_dir/"
}

install_packages() {
	local pacman_packages=()
	local aur_packages=()
	local filtered_pacman=()
	local filtered_aur=()
	local has_code=false
	local has_vscode_bin=false

	if [ ! -f "$PACKAGES_FILE" ]; then
		log "packages.txt not found at $PACKAGES_FILE, skipping package installation"
		return
	fi

	while IFS= read -r line; do
		line="${line%%#*}"
		line="${line%${line##*[![:space:]]}}"
		line="${line#${line%%[![:space:]]*}}"
		[ -z "$line" ] && continue

		if [[ "$line" == aur:* ]]; then
			aur_packages+=("${line#aur:}")
		else
			pacman_packages+=("$line")
		fi
	done <"$PACKAGES_FILE"

	for pkg in "${pacman_packages[@]}"; do
		if [[ "$pkg" == "code" ]]; then
			has_code=true
		fi
	done

	for pkg in "${aur_packages[@]}"; do
		if [[ "$pkg" == "visual-studio-code-bin" ]]; then
			has_vscode_bin=true
		fi
	done

	# Prevent known conflict pair from being installed in the same run.
	if "$has_code" && "$has_vscode_bin"; then
		log "Both code and visual-studio-code-bin were requested. Keeping code and skipping visual-studio-code-bin."
	fi

	for pkg in "${pacman_packages[@]}"; do
		if [[ "$pkg" == "code" ]] && is_pkg_installed visual-studio-code-bin; then
			log "Skipping code because visual-studio-code-bin is already installed."
			continue
		fi
		filtered_pacman+=("$pkg")
	done

	for pkg in "${aur_packages[@]}"; do
		if [[ "$pkg" == "visual-studio-code-bin" ]] && "$has_code"; then
			continue
		fi
		if [[ "$pkg" == "visual-studio-code-bin" ]] && is_pkg_installed code; then
			log "Skipping visual-studio-code-bin because code is already installed."
			continue
		fi
		filtered_aur+=("$pkg")
	done

	pacman_packages=("${filtered_pacman[@]}")
	aur_packages=("${filtered_aur[@]}")

	if [ "${#pacman_packages[@]}" -gt 0 ]; then
		log "Installing pacman packages (${#pacman_packages[@]})"
		run_cmd sudo pacman -S --needed --noconfirm "${pacman_packages[@]}"
	fi

	if [ "${#aur_packages[@]}" -gt 0 ]; then
		if ! command -v yay >/dev/null 2>&1; then
			log "AUR packages found but yay is not installed. Skipping AUR packages."
			return
		fi

		log "Installing AUR packages (${#aur_packages[@]})"
		run_cmd yay -S --needed --noconfirm "${aur_packages[@]}"
	fi
}

deploy_dotfiles() {
	[ -d "$DOTFILES_DIR" ] || {
		log "dotfiles directory not found at $DOTFILES_DIR"
		exit 1
	}

	if ! command -v rsync >/dev/null 2>&1; then
		if "$DRY_RUN"; then
			log "DRY-RUN: rsync is required for deployment (would run after install)"
			return
		fi
		log "rsync is required for dotfile deployment. Install it first: sudo pacman -S rsync"
		exit 1
	fi

	sync_dir "$DOTFILES_DIR/hypr" "$HOME/.config/hypr"
	sync_dir "$DOTFILES_DIR/alacritty" "$HOME/.config/alacritty"
	sync_dir "$DOTFILES_DIR/nvim" "$HOME/.config/nvim"
	sync_dir "$DOTFILES_DIR/gtk" "$HOME/.config/gtk"
	sync_dir "$DOTFILES_DIR/launcher" "$HOME/.config/launcher"
	sync_dir "$DOTFILES_DIR/astal" "$HOME/.config/astal"
	sync_dir "$DOTFILES_DIR/vscode" "$HOME/.config/Code/User"
	sync_dir "$DOTFILES_DIR/zsh" "$HOME/.config/zsh"

	if [ -d "$DOTFILES_DIR/sddm/sddm-astronaut-theme" ]; then
		log "SDDM theme detected at $DOTFILES_DIR/sddm/sddm-astronaut-theme"
		log "Copy manually with root privileges when needed:"
		log "  sudo rsync -a '$DOTFILES_DIR/sddm/sddm-astronaut-theme/' '/usr/share/sddm/themes/sddm-astronaut-theme/'"
	fi
}

for arg in "$@"; do
	case "$arg" in
	--dry-run) DRY_RUN=true ;;
	--skip-packages) SKIP_PACKAGES=true ;;
	--skip-dotfiles) SKIP_DOTFILES=true ;;
	--no-backup) NO_BACKUP=true ;;
	-h | --help)
		usage
		exit 0
		;;
	*)
		log "Unknown option: $arg"
		usage
		exit 1
		;;
	esac
done

if [ "$(uname -s)" != "Linux" ]; then
	log "This setup script is intended for Linux (Arch) only."
	exit 1
fi

if ! "$NO_BACKUP"; then
	run_cmd mkdir -p "$BACKUP_DIR"
	log "Backups will be stored in: $BACKUP_DIR"
fi

if ! "$SKIP_PACKAGES"; then
	install_packages
fi

if ! "$SKIP_DOTFILES"; then
	deploy_dotfiles
fi

if [ -x "$ROOT_DIR/scripts/setup-ai-env.sh" ]; then
	log "Running scripts/setup-ai-env.sh"
	run_cmd "$ROOT_DIR/scripts/setup-ai-env.sh"
fi

log "Setup complete."
