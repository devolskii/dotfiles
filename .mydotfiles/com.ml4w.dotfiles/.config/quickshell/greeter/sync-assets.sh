#!/bin/sh
# Copy the wallpaper, matugen colours and avatar where the login screen
# (which runs as the "greeter" user) can read them.
dest=${QS_GREETER_DIR:-/var/lib/qs-greeter}
[ -d "$dest" ] && [ -w "$dest" ] || exit 0

put() { # put <src> <name>: atomic copy, world-readable
    [ -f "$1" ] || return 0
    cp -f "$1" "$dest/.$2.tmp" && chmod 644 "$dest/.$2.tmp" && mv -f "$dest/.$2.tmp" "$dest/$2"
}

put_image() { # put_image <src> <name>: downscaled JPEG, loads fast and handles GIF/PNG/WebP
    [ -f "$1" ] || return 0
    magick "${1}[0]" -resize '1920x1080^' -quality 90 "jpg:$dest/.$2.tmp" 2>/dev/null &&
        chmod 644 "$dest/.$2.tmp" && mv -f "$dest/.$2.tmp" "$dest/$2"
}

# ml4w-wallpaper records the new path before awww shows it: let that settle.
sleep 2

# The last wallpaper set, for monitors without an image of their own.
put_image "$(cat "$HOME/.cache/ml4w/hyprland-dotfiles/current_wallpaper" 2>/dev/null)" wallpaper.jpg

# What each monitor is showing.
timeout 5 awww query --json 2>/dev/null |
    jq -r '.[][] | select(.displaying.image) | "\(.name)\t\(.displaying.image)"' |
    while IFS="$(printf '\t')" read -r monitor image; do
        put_image "$image" "wallpaper-$monitor.jpg"
    done

put "$HOME/.config/ml4w/colors/colors.json" colors.json

for f in "$HOME/.face" "$HOME/.face.icon"; do
    if [ -f "$f" ]; then put "$f" "face-$USER"; break; fi
done

printf '%s\n' "$USER" > "$dest/.user.tmp" && chmod 644 "$dest/.user.tmp" && mv -f "$dest/.user.tmp" "$dest/user"
