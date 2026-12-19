# Start Hyprland (via uwsm) after logging in on tty1; it locks itself on start.
if uwsm check may-start; then
    exec uwsm start hyprland.desktop
fi
