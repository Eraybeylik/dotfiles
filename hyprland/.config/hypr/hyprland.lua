-- Hyprland Lua config (0.55+)
-- https://wiki.hypr.land/Configuring/Start/

---@module 'hl'

------------------
---- MONITORS ----
------------------

hl.monitor({
	output = "HDMI-A-1",
	mode = "1920x1080@180",
	position = "1920x0",
	scale = 1,
})

hl.monitor({
	output = "eDP-1",
	mode = "1920x1080@144",
	position = "0x0",
	scale = 1,
})

-- Program definitions live in programs.lua (used by keybinds.lua)

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
	-- Full env handoff to systemd/dbus before session services start;
	-- fixes slow app launches and portal issues (omarchy approach)
	-- The bar and panels start once their service can see the session
	hl.exec_cmd("systemctl --user import-environment $(env | cut -d'=' -f 1); systemctl --user daemon-reload; systemctl --user reset-failed quickshell.service; systemctl --user restart quickshell.service")
	hl.exec_cmd("dbus-update-activation-environment --systemd --all")

	hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
	hl.exec_cmd("awww-daemon")
	hl.exec_cmd("~/.config/hypr/scripts/restore-wallpaper.sh")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("~/.config/hypr/scripts/power-auto.sh")
	hl.exec_cmd("xdg-user-dirs-update")
	hl.exec_cmd("udiskie --automount --no-tray")
	hl.exec_cmd("blueman-applet")
	-- Machine-local, not tracked in dotfiles; skip silently where absent
	hl.exec_cmd("[ -f ~/.local/bin/news_digest.py ] && /usr/bin/python3 ~/.local/bin/news_digest.py")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_THEME", "capitaine-cursors")
hl.env("XCURSOR_SIZE", "32")
hl.env("HYPRCURSOR_THEME", "capitaine-cursors")
hl.env("HYPRCURSOR_SIZE", "32")

-- Nvidia
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- QT
hl.env("QT_QPA_PLATFORM", "wayland;xcb") -- X11 fallback for apps without Wayland support
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct") -- qt6ct answers to this name too
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")

-- Toolkit Backend Variables
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")

-- XDG Specifications
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Theme colors, rendered by scripts/apply-theme.sh, which also calls this again.
-- dofile, not require: Hyprland reloads itself when a required file changes.
-- Falls back to static Catppuccin colors if not generated yet.
function border_colors()
	local ok, mat = pcall(dofile, os.getenv("HOME") .. "/.config/hypr/matugen/colors.lua")
	if not ok then
		mat = { primary = "b4befe", tertiary = "cba6f7", surface_container_high = "1e1e2e" }
	end
	return {
		active_border = { colors = { "rgba(" .. mat.primary .. "ff)", "rgba(" .. mat.tertiary .. "ff)" }, angle = 45 },
		inactive_border = "rgba(" .. mat.surface_container_high .. "99)",
	}
end

hl.config({
	general = {
		gaps_in = 5,
		gaps_out = 10,
		border_size = 2,

		col = border_colors(),

		resize_on_border = true,
		allow_tearing = false,
		layout = "dwindle",
	},

	decoration = {
		rounding = 12,
		rounding_power = 3,

		active_opacity = 1.0,
		inactive_opacity = 1.0,

		-- Subtle depth: unfocused windows dim slightly
		dim_inactive = true,
		dim_strength = 0.05,

		shadow = {
			enabled = true,
			range = 20,
			render_power = 3,
			color = 0x80000000, -- neutral: a tinted glow on top of the border looked noisy
			color_inactive = 0x4D000000,
		},

		-- Off: multi-sample motion blur on every moving frame caused animation stutter
		motion_blur = {
			enabled = false,
			samples = 7,
		},

		blur = {
			enabled = true,
			size = 6,
			passes = 3,
			new_optimizations = true,
			xray = false,
			noise = 0.01,
			contrast = 1.0, -- >1 washed light wallpapers out to white behind transparent windows
			brightness = 0.85,
			vibrancy = 0.2,
			vibrancy_darkness = 0.0,
		},
	},

	animations = {
		enabled = true,
	},
})

hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("smooth", { type = "bezier", points = { { 0.5, 0 }, { 0.99, 0.99 } } })
hl.curve("snapback", { type = "bezier", points = { { 0.54, 0.42 }, { 0.01, 1.34 } } })
hl.curve("curve", { type = "bezier", points = { { 0.27, 0.7 }, { 0.03, 0.99 } } })
hl.curve("menu_decel", { type = "bezier", points = { { 0.05, 0.82 }, { 0, 1 } } })
hl.curve("menu_accel", { type = "bezier", points = { { 0.20, 0 }, { 0.82, 0.10 } } })
hl.curve("md3_decel", { type = "bezier", points = { { 0.05, 0.80 }, { 0.10, 0.97 } } })
hl.curve("md3_accel", { type = "bezier", points = { { 0.20, 0 }, { 0.80, 0.08 } } })
hl.curve("mac_ease", { type = "bezier", points = { { 0.25, 1 }, { 0.5, 1 } } })
-- The same curves as the Quickshell panels (Theme.qml)
hl.curve("move", { type = "bezier", points = { { 0.38, 1.21 }, { 0.22, 1 } } })
hl.curve("leave", { type = "bezier", points = { { 0.3, 0 }, { 0.8, 0.15 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })

-- Windows run slightly past their place and settle, like the panels
hl.animation({ leaf = "windows", enabled = true, speed = 6, bezier = "move", style = "popin 94%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.4, bezier = "leave", style = "popin 94%" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 6, bezier = "move", style = "popin 94%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 6, bezier = "move" })
hl.animation({ leaf = "layers", enabled = true, speed = 5, bezier = "overshot", style = "slide" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 1.8, bezier = "menu_decel", style = "slide" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "menu_accel" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.6, bezier = "menu_decel" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.8, bezier = "menu_accel" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "fade", enabled = true, speed = 1.8, bezier = "md3_decel" })
hl.animation({ leaf = "fadeDim", enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "md3_decel", style = "fade" })
hl.animation({
	leaf = "specialWorkspace",
	enabled = true,
	speed = 2.3,
	bezier = "md3_decel",
	style = "slidefadevert 15%",
})
-- Rotating shadow gradients force a full repaint every frame (~20% Hyprland CPU idle)
hl.animation({ leaf = "shadowangle", enabled = false, speed = 100, bezier = "linear", style = "loop" })

-- Blur behind the fallback launcher
-- ignore_alpha keeps fully transparent pixels from being blurred.
hl.layer_rule({
	name = "glass-layers",
	match = { namespace = "^rofi$" },
	blur = true,
	ignore_alpha = 0.3,
})

-- Quickshell animates its own panels; Hyprland only adds the blur
hl.layer_rule({
	name = "quickshell-panels",
	match = { namespace = "^quickshell:.*$" },
	blur = true,
	ignore_alpha = 0.3,
	no_anim = true,
})

hl.config({
	dwindle = {
		preserve_split = true,
	},

	master = {
		new_status = "master",
	},

	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		vrr = 0,
		allow_session_lock_restore = true, -- hyprlock may replace a lock screen that died
	},

	cursor = {
		no_hardware_cursors = true,
	},

	xwayland = {
		force_zero_scaling = true, -- no blurry XWayland apps
	},
})

---------------
---- INPUT ----
---------------

hl.config({
	input = {
		kb_layout = "tr",
		follow_mouse = 1,
		sensitivity = 0.5,

		touchpad = {
			natural_scroll = true,
		},
	},
})

hl.device({
	name = "compx-nearlink-mouse-dongle-1",
	sensitivity = -0.5,
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})
-- Up opens the scratchpad (SUPER+S), down the window map (SUPER+TAB)
hl.gesture({
	fingers = 3,
	direction = "up",
	action = "special",
	workspace_name = "magic",
})
hl.gesture({
	fingers = 3,
	direction = "down",
	action = function()
		hl.exec_cmd("qs ipc call menu toggle windows")
	end,
})

hl.config({
	gestures = {
		workspace_swipe_distance = 900, -- higher = more finger travel per workspace
		workspace_swipe_min_speed_to_force = 50, -- higher = quick flicks don't insta-switch
		workspace_swipe_cancel_ratio = 0.5, -- must swipe 50% of distance to commit
	},
})

---------------------
---- KEYBINDINGS ----
---------------------

require("keybinds")

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- Float rules
local floatMatches = {
	{ name = "float-qt5ct", class = "^(qt5ct)$" },
	{ name = "float-qt6ct", class = "^(qt6ct)$" },
	{ name = "float-nwg-look", class = "^(nwg-look)$" },
	{ name = "float-ark", class = "^(org\\.kde\\.ark)$" },
	{ name = "float-pavucontrol", class = "^(pavucontrol)$" },
	{ name = "float-qalculate", class = "^(qalculate-gtk)$" },
	{ name = "float-blueman", class = "^(blueman-manager)$" },
	{ name = "float-nm-editor", class = "^(nm-connection-editor)$" },
	{ name = "float-polkit", class = "^(org\\.kde\\.polkit-kde-authentication-agent-1)$" },
}

for _, m in ipairs(floatMatches) do
	hl.window_rule({
		name = m.name,
		match = { class = m.class, title = m.title },
		float = true,
	})
end

-- File pickers and save dialogs: floating, centered, sane size
hl.window_rule({
	name = "file-dialogs",
	match = { class = "^(xdg-desktop-portal-gtk|org\\.freedesktop\\.impl\\.portal\\.desktop\\.kde)$" },
	float = true,
	center = true,
	size = { 1000, 680 },
})

-- Picture-in-Picture: small, on top, bottom right, on every workspace
hl.window_rule({
	name = "picture-in-picture",
	match = { title = "^([Pp]icture[- ]in[- ][Pp]icture|Pencere içinde pencere)$" },
	float = true,
	pin = true,
	keep_aspect_ratio = true,
	size = { 480, 270 },
	move = "monitor_w-500 monitor_h-290",
})

-- Ignore maximize requests from apps (they break tiling)
hl.window_rule({
	name = "suppress-maximize",
	match = { class = ".*" },
	suppress_event = "maximize",
})

-- Fix drag and drop glitches in XWayland apps
hl.window_rule({
	name = "fix-xwayland-drags",
	match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
	no_focus = true,
})

-- Google Calendar popup (clock panel)
hl.window_rule({
	name = "calendar-popup",
	match = { class = "^chrome-calendar\\.google\\.com.*$" },
	float = true,
	center = true,
	size = { 1100, 760 },
})

-- Opacity rules
local opacityRules = {
	{ name = "opacity-thorium", class = "^(Thorium-browser)$", opacity = "0.90 0.90" },
	{ name = "opacity-opencode", class = "^(OpenCode)$", opacity = "0.80 0.80" },
	{ name = "opacity-arduino", class = "^(Arduino IDE)$", opacity = "0.80 0.80" },
	{ name = "opacity-warp", class = "^(dev\\.warp\\.Warp)$", opacity = "0.80 0.80" },
	{ name = "opacity-obsidian", class = "^(obsidian)$", opacity = "0.80 0.80" },
	{ name = "opacity-thunar", class = "^([Tt]hunar)$", opacity = "0.92 0.92" },
	{ name = "opacity-ark", class = "^(org\\.kde\\.ark)$", opacity = "0.80 0.80" },
}

for _, r in ipairs(opacityRules) do
	hl.window_rule({
		name = r.name,
		match = { class = r.class },
		opacity = r.opacity,
	})
end
