cat << 'EOF' > ~/Introot/install.sh
#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Introot Installer — bspwm + polybar + rofi + dunst + picom + feh + starship
# Compatible : Arch Linux, BlackArch Linux, Kali Linux
# ==============================================================================

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
BACKUP_DIR="$HOME/.config/introot-backup-$(date +%Y%m%d_%H%M%S)"

GREEN="\033[1;32m"
RED="\033[1;31m"
YELLOW="\033[1;33m"
RESET="\033[0m"

info()    { echo -e "${GREEN}[+]${RESET} $1"; }
warn()    { echo -e "${YELLOW}[!]${RESET} $1"; }
error()   { echo -e "${RED}[-]${RESET} $1" >&2; }

if [ "$(id -u)" -eq 0 ]; then
    error "Ne lance pas install.sh en tant que root (lance-le avec ton utilisateur normal, sudo sera demandé si besoin)."
    exit 1
fi

# ------------------------------------------------------------------------------
# 1. Détection de la distribution et installation des paquets
# ------------------------------------------------------------------------------
detect_and_install_packages() {
    info "Détection du système et installation des dépendances..."

    local arch_pkgs=(
        bspwm sxhkd polybar rofi dunst feh xclip xdotool starship kitty alacritty
    )
    local debian_pkgs=(
        bspwm sxhkd polybar rofi dunst picom feh xclip xdotool curl unzip kitty alacritty
    )

    if command -v pacman >/dev/null 2>&1; then
        sudo pacman -Sy --noconfirm
        for pkg in "${arch_pkgs[@]}"; do
            sudo pacman -S --noconfirm --needed "$pkg" || warn "Paquet ignoré ou déjà présent : $pkg"
        done
        # Installe picom uniquement si aucun compositeur picom (ex: picom-simpleanims-git) n'est déjà installé
        if ! command -v picom >/dev/null 2>&1; then
            sudo pacman -S --noconfirm --needed picom || warn "Impossible d'installer picom automatiquement."
        else
            info "Compositeur picom déjà installé ($(picom --version 2>/dev/null || echo 'fork détecté')), conservation de la version actuelle."
        fi
    elif command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update -y
        sudo apt-get install -y "${debian_pkgs[@]}" || true
        if ! command -v starship >/dev/null 2>&1; then
            warn "Installation de Starship via le script officiel..."
            curl -sS https://starship.rs/install.sh | sh -s -- -y
        fi
    else
        warn "Gestionnaire de paquets non reconnu (pacman/apt). Assure-toi que bspwm, sxhkd, polybar, rofi, dunst, picom, feh et starship sont installés."
    fi
}

# ------------------------------------------------------------------------------
# 2. Sauvegarde des configurations existantes
# ------------------------------------------------------------------------------
backup_existing_configs() {
    local targets=("bspwm" "sxhkd" "polybar" "rofi" "dunst" "picom" "kitty" "alacritty")
    local backed_up=0

    mkdir -p "$CONFIG_DIR"

    for item in "${targets[@]}"; do
        if [ -e "$CONFIG_DIR/$item" ] && [ ! -L "$CONFIG_DIR/$item" ]; then
            mkdir -p "$BACKUP_DIR"
            mv "$CONFIG_DIR/$item" "$BACKUP_DIR/"
            backed_up=1
        fi
    done

    if [ "$backed_up" -eq 1 ]; then
        info "Anciennes configurations sauvegardées dans : $BACKUP_DIR"
    fi
}

# ------------------------------------------------------------------------------
# 3. Déploiement des configurations et scripts Introot
# ------------------------------------------------------------------------------
deploy_configs_and_scripts() {
    info "Copie des fichiers de configuration vers $CONFIG_DIR..."

    if [ -d "$REPO_DIR/config" ]; then
        cp -rf "$REPO_DIR/config/." "$CONFIG_DIR/"
    fi

    if [ -f "$REPO_DIR/config/starship/starship.toml" ]; then
        cp -f "$REPO_DIR/config/starship/starship.toml" "$CONFIG_DIR/starship.toml"
    fi

    mkdir -p "$HOME/Introot/scripts" "$HOME/Introot/wallpapers"

    if [ -d "$REPO_DIR/scripts" ]; then
        cp -rf "$REPO_DIR/scripts/." "$HOME/Introot/scripts/"
    fi

    if [ ! -f "$HOME/Introot/scripts/random-wallpaper.sh" ]; then
        cat << 'WP_SCRIPT' > "$HOME/Introot/scripts/random-wallpaper.sh"
#!/usr/bin/env bash

WALLPAPER_DIR="$HOME/Introot/wallpapers"
[ -d "$WALLPAPER_DIR" ] || exit 1

WALLPAPER=$(find "$WALLPAPER_DIR" -maxdepth 1 -type f \( \
    -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \
\) | shuf -n 1)

if [ -n "$WALLPAPER" ] && command -v feh >/dev/null 2>&1; then
    feh --bg-fill "$WALLPAPER"
fi
WP_SCRIPT
    fi

    chmod +x "$HOME/Introot/scripts/"*.sh 2>/dev/null || true

    if [ -d "$REPO_DIR/wallpapers" ] && [ "$(ls -A "$REPO_DIR/wallpapers" 2>/dev/null)" ]; then
        cp -rf "$REPO_DIR/wallpapers/." "$HOME/Introot/wallpapers/"
        info "Fonds d'écran copiés dans ~/Introot/wallpapers/"
    else
        warn "Aucun fond d'écran trouvé dans $REPO_DIR/wallpapers."
    fi
}

# ------------------------------------------------------------------------------
# 4. Configuration de bspwmrc (fond d'écran aléatoire au démarrage)
# ------------------------------------------------------------------------------
configure_bspwm_startup() {
    local bspwmrc="$CONFIG_DIR/bspwm/bspwmrc"
    mkdir -p "$(dirname "$bspwmrc")"

    if [ ! -f "$bspwmrc" ]; then
        cat << 'BSPWM_RC' > "$bspwmrc"
#!/usr/bin/env bash

pgrep -x sxhkd > /dev/null || sxhkd &

bspc monitor -d 1 2 3 4 5 6

bspc config border_width         2
bspc config window_gap          10
bspc config split_ratio          0.52
bspc config borderless_monocle   true
bspc config gapless_monocle      true

bspc config normal_border_color  "#1f2933"
bspc config active_border_color  "#00ff66"
bspc config focused_border_color "#ff2a4b"
bspc config presel_feedback_color "#00ff66"

"$HOME/Introot/scripts/random-wallpaper.sh" &
BSPWM_RC
    else
        sed -i '/introot-default\.png/d' "$bspwmrc"
        if ! grep -q "random-wallpaper.sh" "$bspwmrc"; then
            echo '"$HOME/Introot/scripts/random-wallpaper.sh" &' >> "$bspwmrc"
        fi
    fi

    chmod +x "$bspwmrc"
}

# ------------------------------------------------------------------------------
# 5. Activation de Starship dans Bash et Zsh
# ------------------------------------------------------------------------------
configure_shells() {
    info "Configuration du prompt Starship dans les shells..."

    for rc_file in "$HOME/.bashrc" "$HOME/.zshrc"; do
        if [ -f "$rc_file" ]; then
            if grep -q "starship init bash" "$rc_file" || grep -q "starship init zsh" "$rc_file"; then
                continue
            fi
            if [ "$(basename "$rc_file")" = ".bashrc" ]; then
                echo 'eval "$(starship init bash)"' >> "$rc_file"
            elif [ "$(basename "$rc_file")" = ".zshrc" ]; then
                echo 'eval "$(starship init zsh)"' >> "$rc_file"
            fi
        fi
    done
}

main() {
    detect_and_install_packages
    backup_existing_configs
    deploy_configs_and_scripts
    configure_bspwm_startup
    configure_shells

    info "Installation Introot terminée avec succès !"
    echo -e "  - Fonds d'écran aléatoires : ${GREEN}activés au démarrage de bspwm${RESET}"
    echo -e "  - Raccourcis : ${GREEN}Super + F1${RESET} (voir SHORTCUTS.md)"
    echo -e "  - Redémarre ta session bspwm (Super + Alt + r) ou ouvre un nouveau terminal."
}

main "$@"
EOF

chmod +x ~/Introot/install.sh
