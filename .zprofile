# Fallback: start Hyprland (via uwsm) after a text-console login on tty1.
# Normal logins go through greetd (~/.config/quickshell/greeter).
if uwsm check may-start; then
    exec uwsm start hyprland.desktop
fi
