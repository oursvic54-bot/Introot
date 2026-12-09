mkdir -p ~/Introot/scripts

cat << 'EOF' > ~/Introot/scripts/show-shortcuts.sh
#!/usr/bin/env bash

SHORTCUTS_FILE="$HOME/Introot/SHORTCUTS.md"

if [ ! -f "$SHORTCUTS_FILE" ]; then
    notify-send -u critical "Introot" "Fichier SHORTCUTS.md introuvable."
    exit 1
fi

grep -E '^\| `.*`' "$SHORTCUTS_FILE" \
    | sed -E 's/^\| `([^`]+)` \| (.*) \|$/\1  →  \2/' \
    | rofi -dmenu -i -p "RACCOURCIS" -theme-str 'window {width: 680px;} listview {lines: 14;}'
EOF

chmod +x ~/Introot/scripts/show-shortcuts.sh
