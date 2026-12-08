#!/usr/bin/env bash
set -euo pipefail

echo "[*] Installation des paquets pour Arch / BlackArch..."

sudo pacman -Syu --needed --noconfirm \
    xorg-server xorg-xinit xorg-xrandr \
    bspwm sxhkd \
    lightdm lightdm-gtk-greeter \
    picom polybar rofi dunst feh \
    kitty alacritty \
    starship bat eza neovim git curl unzip \
    ttf-jetbrains-mono-nerd noto-fonts

echo "[*] Activation de LightDM..."
sudo systemctl enable lightdm.service
