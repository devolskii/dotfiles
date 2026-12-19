#!/bin/sh
# Copy the wallpaper, matugen colours and avatar where the login screen
# (which runs as the "greeter" user) can read them.
dest=${QS_GREETER_DIR:-/var/lib/qs-greeter}
[ -d "$dest" ] && [ -w "$dest" ] || exit 0

put() { # put <src> <name>: atomic copy, world-readable
    [ -f "$1" ] || return 0
    cp -f "$1" "$dest/.$2.tmp" && chmod 644 "$dest/.$2.tmp" && mv -f "$dest/.$2.tmp" "$dest/$2"
}

wp=$(cat "$HOME/.cache/ml4w/hyprland-dotfiles/current_wallpaper" 2>/dev/null)
if [ -f "$wp" ]; then
    # Downscaled JPEG: loads fast, and handles GIF/PNG/WebP wallpapers too.
    if magick "${wp}[0]" -resize '1920x1080^' -quality 90 "$dest/.wallpaper.jpg.tmp" 2>/dev/null; then
        chmod 644 "$dest/.wallpaper.jpg.tmp" && mv -f "$dest/.wallpaper.jpg.tmp" "$dest/wallpaper.jpg"
    fi
fi

put "$HOME/.config/ml4w/colors/colors.json" colors.json

for f in "$HOME/.face" "$HOME/.face.icon"; do
    if [ -f "$f" ]; then put "$f" "face-$USER"; break; fi
done

printf '%s\n' "$USER" > "$dest/.user.tmp" && chmod 644 "$dest/.user.tmp" && mv -f "$dest/.user.tmp" "$dest/user"
