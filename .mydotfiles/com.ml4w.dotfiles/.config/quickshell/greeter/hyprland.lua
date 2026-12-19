-- Minimal Hyprland that only hosts the Quickshell login screen.
-- Installed to /etc/greetd/hyprland.lua and run by greetd as the "greeter" user.

-- Same monitor layout as the desktop (~/.config/hypr/monitors.lua).
hl.monitor({
    output = "desc:Samsung Electric Company C24F390 H4ZR903294",
    mode = "1920x1080@60.0",
    position = "1919x0",
    scale = 1.0,
    vrr = 0
})
hl.monitor({
    output = "desc:AU Optronics 0x499F",
    mode = "1920x1080@60.06",
    position = "-1x-1",
    scale = 1,
    vrr = 0
})

hl.config({
    input = {
        kb_layout  = "us",
        kb_options = "grp:alt_shift_toggle",
        touchpad   = { natural_scroll = true },
    },
    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        background_color         = 0xff101418,
    },
    animations = { enabled = false },
    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },
})

-- When the login screen exits (after a login, or if it crashes), end this
-- compositor: greetd then starts the user's session, or a fresh greeter.
hl.on("hyprland.start", function ()
    hl.exec_cmd("sh -c 'quickshell -n -p /etc/greetd/quickshell/shell.qml; hyprctl dispatch \"hl.dsp.exit()\"'")
end)
