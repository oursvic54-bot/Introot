#!/usr/bin/env bash
set -euo pipefail

INTROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config/introot_backup_$(date +%Y%m%d_%H%M%S)"

echo "=========================================="
echo "   Installation de l'interface Introot    "
echo "=========================================="

# 1. Détection de la distribution
if [ -f /etc/os-release ]; then
    . /etc/os-release
    DISTRO_ID="${ID:-unknown}"
    DISTRO_LIKE="${ID_LIKE:-}"
else
    echo "[ERREUR] Impossible de détecter la distribution (/etc/os-release manquant)."
    exit 1
fi

echo "[*] Système détecté : $DISTRO_ID"

case "$DISTRO_ID" in
    arch|blackarch)
        bash "$INTROOT_DIR/scripts/install_arch.sh"
        ;;
    kali)
        bash "$INTROOT_DIR/scripts/install_kali.sh"
        ;;
    *)
        if [[ "$DISTRO_LIKE" == *"arch"* ]]; then
            bash "$INTROOT_DIR/scripts/install_arch.sh"
        elif [[ "$DISTRO_LIKE" == *"debian"* ]]; then
            bash "$INTROOT_DIR/scripts/install_kali.sh"
        else
            echo "[ERREUR] Distribution non supportée ($DISTRO_ID). Introot supporte Arch, BlackArch et Kali."
            exit 1
        fi
        ;;
esac

# 2. Sauvegarde des anciennes configurations si existantes
echo "[*] Sauvegarde des configurations existantes dans $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR" "$HOME/.config"

MODULES=(bspwm sxhkd polybar rofi dunst picom kitty alacritty)
for mod in "${MODULES[@]}"; do
    if [ -d "$HOME/.config/$mod" ]; then
        cp -r "$HOME/.config/$mod" "$BACKUP_DIR/"
    fi
done

# 3. Déploiement des configurations Introot
echo "[*] Déploiement des fichiers de configuration Introot..."
for mod in "${MODULES[@]}"; do
    if [ -d "$INTROOT_DIR/config/$mod" ] && [ "$(ls -A "$INTROOT_DIR/config/$mod")" ]; then
        rm -rf "$HOME/.config/$mod"
        cp -r "$INTROOT_DIR/config/$mod" "$HOME/.config/$mod"
    fi
done

# 4. Permissions d'exécution sur les scripts
chmod +x "$HOME/.config/bspwm/bspwmrc" 2>/dev/null || true
find "$HOME/.config/polybar" -type f -name "*.sh" -exec chmod +x {} \; 2>/dev/null || true
find "$HOME/.config/bspwm" -type f -name "*.sh" -exec chmod +x {} \; 2>/dev/null || true

echo "=========================================="
echo "   Introot est installé avec succès !     "
echo "=========================================="
