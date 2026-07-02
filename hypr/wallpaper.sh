#!/usr/bin/env bash
WALLPAPER_DIR="$HOME/Pictures/Wallpapers/"
INTERVAL=300 # seconds between wallpapers

while true; do
    FILE=$(find "$WALLPAPER_DIR" -type f | shuf -n1)
    swww img "$FILE" --transition-type fade --transition-duration 2
    matugen image "$FILE"
    #~/.config/hypr/apply_matugen_colors.sh
    sleep "$INTERVAL"
done
