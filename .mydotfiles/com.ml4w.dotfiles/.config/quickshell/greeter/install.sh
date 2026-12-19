#!/usr/bin/env bash
# Install the Quickshell login screen under greetd and turn off tty1 auto-login.
# Run with sudo. Re-run after editing the greeter files to update /etc/greetd.
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Run with sudo." >&2; exit 1; }
owner=${SUDO_USER:?Run with sudo from your own account}
src=$(dirname "$(readlink -f "$0")")

# 1. greetd (creates the "greeter" user)
pacman -S --needed --noconfirm greetd

# 2. Login screen files, readable by the greeter user
install -d -m 755 /etc/greetd/quickshell
install -m 644 "$src"/*.qml /etc/greetd/quickshell/
install -m 644 "$src/hyprland.lua" /etc/greetd/hyprland.lua
install -m 755 "$src/greetd-session.sh" /etc/greetd/greetd-session.sh

# 3. Wallpaper/colour/avatar drop-off, written by your session, read by the greeter
install -d -m 755 -o "$owner" -g "$(id -gn "$owner")" /var/lib/qs-greeter

# 4. Greeter user needs a writable home for Hyprland/Quickshell state
ghome=$(getent passwd greeter | cut -d: -f6)
if [ -n "$ghome" ] && [ "$ghome" != "/" ]; then
    install -d -m 750 -o greeter -g greeter "$ghome"
fi

# 5. greetd config
cat > /etc/greetd/config.toml <<'EOF'
[terminal]
vt = 1

[default_session]
command = "start-hyprland -- --config /etc/greetd/hyprland.lua"
user = "greeter"
EOF

# 6. Turn off tty1 auto-login (kept as .bak, which systemd ignores)
d=/etc/systemd/system/getty@tty1.service.d
if [ -f "$d/autologin.conf" ]; then
    mv "$d/autologin.conf" "$d/autologin.conf.bak"
fi

# 7. Start greetd at boot (not now: that would take over this session's VT)
systemctl daemon-reload
# Only one display manager can be enabled: turn off whichever holds the slot.
current=$(readlink -f /etc/systemd/system/display-manager.service 2>/dev/null || true)
if [ -n "$current" ] && [ "$(basename "$current")" != greetd.service ]; then
    echo "Disabling $(basename "$current")"
    systemctl disable "$(basename "$current")"
fi
systemctl enable greetd.service

echo
echo "Done. The login screen appears at next boot."
echo "If it ever fails: Ctrl+Alt+F2, log in, and run: sudo $src/uninstall.sh"
