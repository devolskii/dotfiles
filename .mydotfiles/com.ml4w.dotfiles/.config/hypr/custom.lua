-- ~/.config/hypr/conf/custom.lua
-- Start the ML4W power menu once at login.
-- "ml4w-powermenu start" does nothing if it is already running.

hl.on("hyprland.start", function()
	hl.exec_cmd("setsid -f " .. os.getenv("HOME") .. "/.local/bin/ml4w-powermenu start")
end)

hl.layer_rule({
	name = "no-anim-powermenu",
	match = { namespace = "^ml4w-powermenu$" },
	no_anim = true,
})

-- Let the power menu handle its own exit animation
hl.animation({ leaf = "layersOut", enabled = false })
hl.animation({ leaf = "fadeLayersOut", enabled = false })

-- Enforce smooth subpixel font rendering for GTK/Wayland apps
hl.on("hyprland.start", function()
	hl.exec_cmd("gsettings set org.gnome.desktop.interface font-antialiasing 'rgba'")
	hl.exec_cmd("gsettings set org.gnome.desktop.interface font-hinting 'slight'")
end)

-- Optional: Force 1080p @ 60Hz with integer scale 1 (uncomment if nwg-displays didn't stick)
-- hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "auto", scale = 1 })

-- Float XDM and the volume control (pavucontrol) instead of tiling
hl.window_rule({
	name = "float-xdm",
	match = { class = "^(xdm-app)$" },
	float = true,
	center = true,
})

hl.window_rule({
	name = "float-pavucontrol",
	match = { class = "^(org\\.pulseaudio\\.pavucontrol)$" },
	float = true,
	center = true,
	size = "700 600",
})

-- XDM main window: compact, IDM-style size (download dialogs keep their own size)
hl.window_rule({
	name = "size-xdm-main",
	match = { class = "^(xdm-app)$", title = "^(Xtreme Download Manager)$" },
	size = "820 500",
})
