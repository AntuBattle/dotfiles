#!/usr/bin/env bash
COLOR_FILE="$HOME/.config/hypr/matugen_colors.json"

# Extract colors from JSON (example: primary, secondary)
PRIMARY=$(jq -r '.primary' "$COLOR_FILE")
SECONDARY=$(jq -r '.secondary' "$COLOR_FILE")

# Update Hyprland borders
hyprctl keyword general:border_color "$PRIMARY"
hyprctl keyword general:inactive_border_color "$SECONDARY"

# Update hyprpanel colors (assuming hyprpanel reads env or config)
sed -i "s/^PRIMARY=.*/PRIMARY=$PRIMARY/" ~/.config/hypr/hyprpanel.conf
sed -i "s/^SECONDARY=.*/SECONDARY=$SECONDARY/" ~/.config/hypr/hyprpanel.conf

# Reload hyprpanel to apply colors
pkill -USR1 hyprpanel
