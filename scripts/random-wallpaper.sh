mkdir -p ~/Introot/scripts

cat << 'EOF' > ~/Introot/scripts/random-wallpaper.sh
#!/usr/bin/env bash

WALLPAPER_DIR="$HOME/Introot/wallpapers"

if [ ! -d "$WALLPAPER_DIR" ]; then
    exit 1
fi

WALLPAPER=$(find "$WALLPAPER_DIR" -maxdepth 1 -type f \( \
    -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \
\) | shuf -n 1)

if [ -n "$WALLPAPER" ]; then
    feh --bg-fill "$WALLPAPER"
fi
EOF

chmod +x ~/Introot/scripts/random-wallpaper.sh
