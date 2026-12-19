#!/usr/bin/env bash

OUTPUT_IMG="/tmp/hyprlock-glava.png"

# 1. Start Glava using the module flag (-m radial) if not running
if ! pgrep -x "glava" > /dev/null; then
    glava -m radial > /dev/null 2>&1 &
    sleep 0.5 # Wait for window to render
fi

# 2. Get exact geometry of the Glava window from Hyprland
GLAVA_GEOM=$(hyprctl clients -j | jq -r '.[] | select(.class=="GLava" or .class=="glava") | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"' | head -n 1)

# 3. Snapshot the Glava window region
if [ -n "$GLAVA_GEOM" ]; then
    grim -g "$GLAVA_GEOM" "$OUTPUT_IMG"
else
    # Fallback transparent canvas
    convert -size 400x400 xc:transparent "$OUTPUT_IMG" 2>/dev/null
fi
