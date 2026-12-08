#!/usr/bin/env bash

# Arrêter les instances polybar déjà actives
killall -q polybar

# Attendre la fermeture complète des processus
while pgrep -u $UID -x polybar >/dev/null; do sleep 0.5; done

# Détection automatique des interfaces réseau actives (Wi-Fi et Ethernet)
export DEFAULT_WLAN=$(ip -o link show | awk -F': ' '{print $2}' | grep -E '^wl' | head -n1)
export DEFAULT_ETH=$(ip -o link show | awk -F': ' '{print $2}' | grep -E '^(en|eth)' | head -n1)

# Lancement de la barre sur tous les écrans connectés
if type "xrandr" >/dev/null 2>&1; then
    for m in $(xrandr --query | grep " connected" | cut -d" " -f1); do
        MONITOR=$m polybar --reload introot -c "$HOME/.config/polybar/config.ini" &
    done
else
    polybar --reload introot -c "$HOME/.config/polybar/config.ini" &
fi
