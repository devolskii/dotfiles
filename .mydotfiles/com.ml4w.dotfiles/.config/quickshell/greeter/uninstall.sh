#!/usr/bin/env bash
# Undo install.sh: back to tty1 auto-login. Run with sudo.
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Run with sudo." >&2; exit 1; }

systemctl disable greetd.service || true
d=/etc/systemd/system/getty@tty1.service.d
if [ -f "$d/autologin.conf.bak" ]; then
    mv "$d/autologin.conf.bak" "$d/autologin.conf"
fi
systemctl daemon-reload
echo "greetd disabled and auto-login restored. Reboot to apply."
echo "Note: re-add the lock line to ~/.config/hypr/conf/autostart.lua if you want the lock at startup again."
