#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════╗
# ║         ORTY'S DOTFILES — Artix Linux / dinit / Hyprland        ║
# ╚══════════════════════════════════════════════════════════════════╝
# Tested on: Artix Linux (dinit)
# Author: orty
# Repo: https://github.com/orty/dotfiles

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
BIN_DIR="$HOME/.local/bin"
WALLPAPER_DIR="$HOME/Pictures/Wallpapers"

# ── Colours ──────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

info()    { echo -e "${CYAN}${BOLD}[INFO]${RESET}  $*"; }
success() { echo -e "${GREEN}${BOLD}[OK]${RESET}    $*"; }
warn()    { echo -e "${YELLOW}${BOLD}[WARN]${RESET}  $*"; }
error()   { echo -e "${RED}${BOLD}[ERROR]${RESET} $*" >&2; }

# ── Prompt helper ────────────────────────────────────────────────────
ask() {
    local prompt="$1"
    echo -e "\n${BOLD}${YELLOW}▶ $prompt${RESET} [y/N] "
    read -r answer
    [[ "$answer" =~ ^[Yy]$ ]]
}

# ── Symlink helper ───────────────────────────────────────────────────
# Usage: symlink <source_in_dotfiles> <target_in_home>
symlink() {
    local src="$DOTFILES_DIR/$1"
    local dst="$2"

    if [[ ! -e "$src" ]]; then
        warn "Source not found, skipping: $src"
        return
    fi

    # Backup existing file / dir (but not if it's already our symlink)
    if [[ -e "$dst" && ! -L "$dst" ]]; then
        warn "Backing up existing $dst → $dst.bak"
        mv "$dst" "$dst.bak"
    elif [[ -L "$dst" ]]; then
        rm "$dst"
    fi

    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    success "Linked $dst"
}

# ════════════════════════════════════════════════════════════════════
# 1. PACKAGES
# ════════════════════════════════════════════════════════════════════
install_packages() {
    info "Checking for yay..."
    if ! command -v yay &>/dev/null; then
        info "yay not found — installing from AUR..."
        sudo pacman -S --needed --noconfirm git base-devel
        tmpdir=$(mktemp -d)
        git clone https://aur.archlinux.org/yay.git "$tmpdir/yay"
        (cd "$tmpdir/yay" && makepkg -si --noconfirm)
        rm -rf "$tmpdir"
    fi

    # ── Pacman packages ──────────────────────────────────────────────
    PACMAN_PKGS=(
        # Wayland / Hyprland
        hyprland
        xdg-desktop-portal-hyprland
        xdg-desktop-portal-gtk
        polkit-kde-agent
        qt5-wayland
        qt6-wayland

        # Audio (pipewire stack)
        pipewire
        pipewire-pulse
        pipewire-alsa
        wireplumber

        # Status bar & launcher
        waybar
        wofi

        # Terminal & shell
        kitty
        fish

        # File manager
        dolphin

        # Wallpaper
        swww
        python-pywal

        # Notifications
        dunst
        libnotify

        # Fonts & icons
        ttf-jetbrains-mono-nerd
        ttf-nerd-fonts-symbols

        # Utils
        brightnessctl
        playerctl
        wl-clipboard
        grim
        slurp
        firefox
    )

    info "Installing pacman packages..."
    sudo pacman -S --needed --noconfirm "${PACMAN_PKGS[@]}"
    success "Pacman packages installed."

    # ── AUR packages ─────────────────────────────────────────────────
    AUR_PKGS=(
        waypaper
    )

    info "Installing AUR packages..."
    yay -S --needed --noconfirm "${AUR_PKGS[@]}"
    success "AUR packages installed."
}

# ════════════════════════════════════════════════════════════════════
# 2. DIRECTORY STRUCTURE
# ════════════════════════════════════════════════════════════════════
setup_dirs() {
    info "Creating directory structure..."

    local dirs=(
        "$CONFIG_DIR/hypr"
        "$CONFIG_DIR/waybar"
        "$CONFIG_DIR/wofi"
        "$CONFIG_DIR/kitty"
        "$CONFIG_DIR/waypaper"
        "$BIN_DIR"
        "$WALLPAPER_DIR"
        "$HOME/.cache/wal"
    )

    for d in "${dirs[@]}"; do
        mkdir -p "$d"
        success "Created $d"
    done
}

# ════════════════════════════════════════════════════════════════════
# 3. SYMLINK CONFIG FILES
# ════════════════════════════════════════════════════════════════════
link_configs() {
    info "Symlinking config files..."

    # Hyprland
    symlink ".config/hypr/hyprland.conf"   "$CONFIG_DIR/hypr/hyprland.conf"

    # Kitty
    symlink ".config/kitty/kitty.conf"     "$CONFIG_DIR/kitty/kitty.conf"

    # Waybar
    symlink ".config/waybar/config.jsonc"  "$CONFIG_DIR/waybar/config.jsonc"
    symlink ".config/waybar/style.css"     "$CONFIG_DIR/waybar/style.css"

    # Wofi
    symlink ".config/wofi/style.css"       "$CONFIG_DIR/wofi/style.css"

    # Waypaper
    symlink ".config/waypaper/config.ini"  "$CONFIG_DIR/waypaper/config.ini"

    # Scripts
    symlink "scripts/power.sh"             "$BIN_DIR/power.sh"
    chmod +x "$BIN_DIR/power.sh"

    success "All configs linked."
}

# ════════════════════════════════════════════════════════════════════
# 4. DINIT SERVICES
# ════════════════════════════════════════════════════════════════════
# Artix dinit user services live at ~/.config/dinit.d/
# and are started with: dinitctl --user start <service>
enable_dinit_services() {
    info "Setting up dinit user services..."

    local user_dinitd="$CONFIG_DIR/dinit.d"
    mkdir -p "$user_dinitd"

    # ── pipewire user service ────────────────────────────────────────
    cat > "$user_dinitd/pipewire" <<'EOF'
type = process
command = /usr/bin/pipewire
smooth-recovery = true
EOF
    success "Created dinit user service: pipewire"

    # ── pipewire-pulse user service ──────────────────────────────────
    cat > "$user_dinitd/pipewire-pulse" <<'EOF'
type = process
command = /usr/bin/pipewire-pulse
smooth-recovery = true
depends-on = pipewire
EOF
    success "Created dinit user service: pipewire-pulse"

    # ── wireplumber user service ─────────────────────────────────────
    cat > "$user_dinitd/wireplumber" <<'EOF'
type = process
command = /usr/bin/wireplumber
smooth-recovery = true
depends-on = pipewire
EOF
    success "Created dinit user service: wireplumber"

    info "Enabling dinit user services (requires running user dinit session)..."

    if dinitctl --user status &>/dev/null 2>&1; then
        for svc in pipewire pipewire-pulse wireplumber; do
            if dinitctl --user enable "$svc" 2>/dev/null; then
                success "Enabled: $svc"
            else
                warn "Could not enable $svc — enable manually with: dinitctl --user enable $svc"
            fi
        done
    else
        warn "User dinit session not running."
        warn "Start it, then run: dinitctl --user enable pipewire pipewire-pulse wireplumber"
    fi

    # ── fish as default shell ────────────────────────────────────────
    if [[ "$SHELL" != "$(command -v fish)" ]]; then
        info "Setting fish as default shell..."
        if grep -q fish /etc/shells; then
            chsh -s "$(command -v fish)"
            success "Default shell set to fish."
        else
            warn "fish not in /etc/shells. Add it manually then run: chsh -s $(command -v fish)"
        fi
    fi
}

# ════════════════════════════════════════════════════════════════════
# 5. POST-INSTALL NOTES
# ════════════════════════════════════════════════════════════════════
print_notes() {
    echo ""
    echo -e "${BOLD}${GREEN}╔══════════════════════════════════════════════╗"
    echo -e "║           Installation complete! 🎉          ║"
    echo -e "╚══════════════════════════════════════════════╝${RESET}"
    echo ""
    echo -e "${BOLD}Next steps:${RESET}"
    echo -e "  1. Drop a wallpaper into ${CYAN}$WALLPAPER_DIR${RESET}"
    echo -e "  2. Update the wallpaper path in ${CYAN}~/.config/waypaper/config.ini${RESET}"
    echo -e "  3. Log in to Hyprland from your display manager"
    echo -e "  4. Run ${CYAN}waypaper${RESET} to pick a wallpaper and generate wal colours"
    echo -e "  5. If audio isn't working: ${CYAN}dinitctl --user start pipewire${RESET}"
    echo ""
    echo -e "${YELLOW}Keybindings:${RESET}"
    echo -e "  SUPER + RETURN     → kitty"
    echo -e "  SUPER + SPACE      → wofi launcher"
    echo -e "  SUPER + M          → power menu"
    echo -e "  SUPER + B          → firefox"
    echo -e "  SUPER + E          → dolphin"
    echo -e "  SUPER + Q          → close window"
    echo ""
}

# ════════════════════════════════════════════════════════════════════
# MAIN
# ════════════════════════════════════════════════════════════════════
main() {
    echo -e "${BOLD}${CYAN}"
    echo "  ╔═══════════════════════════════════════════╗"
    echo "  ║  orty's dotfiles — Artix dinit + Hyprland ║"
    echo "  ╚═══════════════════════════════════════════╝"
    echo -e "${RESET}"

    ask "Install packages (pacman + yay)?"    && install_packages
    ask "Set up config directory structure?"   && setup_dirs
    ask "Symlink config files?"               && link_configs
    ask "Set up & enable dinit user services?" && enable_dinit_services

    print_notes
}

main "$@"
