---------------------
---- KEYBINDINGS ----
---------------------
-- https://wiki.hypr.land/Configuring/Basics/Binds/

---@module 'hl'

local programs = require("programs")

local mainMod = "SUPER"

-- Applications
hl.bind(mainMod .. " + RETURN",    hl.dsp.exec_cmd(programs.terminal), { description = "Terminal" })
hl.bind(mainMod .. " + W",         hl.dsp.exec_cmd(programs.browser), { description = "Browser" })
hl.bind(mainMod .. " + O",         hl.dsp.exec_cmd(programs.notes), { description = "Notes" })
hl.bind(mainMod .. " + C",         hl.dsp.exec_cmd(programs.editor), { description = "Editor" })
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd(programs.editorAlt), { description = "Sublime Text" })
hl.bind(mainMod .. " + E",         hl.dsp.exec_cmd(programs.fileManager), { description = "Files" })
hl.bind(mainMod .. " + R",         hl.dsp.exec_cmd(programs.menu), { description = "App menu" })

-- Window switcher (overview alternative)
hl.bind(mainMod .. " + TAB",       hl.dsp.exec_cmd("qs ipc call menu toggle windows || ~/.config/rofi/launchers/window-switcher.sh"), { description = "Window switcher" })

-- Web search
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd("qs ipc call menu toggle web || ~/.config/rofi/scripts/websearch.sh"), { description = "Web menu" })

-- Keybind cheatsheet
hl.bind(mainMod .. " + K", hl.dsp.exec_cmd("qs ipc call menu toggle keys || ~/.config/hypr/scripts/keybinds-cheatsheet.sh"), { description = "Shortcut list" })

-- System menu (capture / wallpaper / toggle / power)
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("qs ipc call menu toggle system || ~/.config/hypr/scripts/sysmenu.sh"), { description = "System menu" })

-- Webapp launcher (chrome --app windows, list in ~/.config/rofi/webapps.list)
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd("qs ipc call menu toggle web || ~/.config/rofi/scripts/webapp.sh"), { description = "Web apps" })

-- Window management
hl.bind(mainMod .. " + Q",         hl.dsp.window.close(), { description = "Close window" })
hl.bind(mainMod .. " + M",         hl.dsp.exec_cmd("qs ipc call power toggle logout || ~/.config/hypr/scripts/confirm-exit.sh"), { description = "Log out" })
hl.bind(mainMod .. " + F",         hl.dsp.window.float({ action = "toggle" }), { description = "Float window" })
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ action = "toggle" }), { description = "Fullscreen" })

-- Flip the split direction (side by side / stacked)
hl.bind(mainMod .. " + J",         hl.dsp.layout("togglesplit"), { description = "Flip the split" })

-- Move focus with arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }), { description = "Focus left" })
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }), { description = "Focus right" })
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }), { description = "Focus up" })
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }), { description = "Focus down" })

-- Move windows with SHIFT + arrow keys
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }), { description = "Move window left" })
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }), { description = "Move window right" })
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }), { description = "Move window up" })
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }), { description = "Move window down" })

-- Resize the active window with CTRL + arrow keys
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { repeating = true, description = "Resize: narrower" })
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.resize({ x = 40, y = 0, relative = true }),  { repeating = true, description = "Resize: wider" })
hl.bind(mainMod .. " + CTRL + up",    hl.dsp.window.resize({ x = 0, y = -40, relative = true }), { repeating = true, description = "Resize: shorter" })
hl.bind(mainMod .. " + CTRL + down",  hl.dsp.window.resize({ x = 0, y = 40, relative = true }),  { repeating = true, description = "Resize: taller" })

-- Send the active window to the monitor on that side
hl.bind(mainMod .. " + CTRL + SHIFT + left",  hl.dsp.window.move({ monitor = "l" }), { description = "Window to the left monitor" })
hl.bind(mainMod .. " + CTRL + SHIFT + right", hl.dsp.window.move({ monitor = "r" }), { description = "Window to the right monitor" })

-- Switch workspaces - mouse hangi monitördeyse oraya geç
-- Move active window to workspace with SHIFT
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,            hl.dsp.focus({ workspace = i, on_current_monitor = true }), i == 1 and { description = "Go to workspace" } or {})
    hl.bind(mainMod .. " + SHIFT + " .. key,    hl.dsp.window.move({ workspace = i }), i == 1 and { description = "Move window to workspace" } or {})
end

-- Special workspace
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"), { description = "Scratchpad" })
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }), { description = "Move window to scratchpad" })

-- Scroll through workspaces
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e+1" }), { description = "Next workspace" })
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e-1" }), { description = "Previous workspace" })

-- Move/resize windows with mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true, description = "Move window" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize window" })

-- Clipboard
hl.bind("SUPER + V", hl.dsp.exec_cmd("qs ipc call menu toggle clipboard || ~/.config/rofi/scripts/cliphist.sh"), { description = "Clipboard" })

-- Wallpaper picker
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("qs ipc call wallpapers toggle || ~/.config/hypr/scripts/wallSelect.sh"), { description = "Wallpaper picker" })

-- Color Picker
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(programs.colorPicker .. " | wl-copy"), { description = "Pick a color" })

-- Calculator
hl.bind(mainMod .. " + equal", hl.dsp.exec_cmd(programs.calculator), { description = "Calculator" })
hl.bind("XF86Calculator",        hl.dsp.exec_cmd(programs.calculator), { description = "Calculator" })

-- Screen locking
hl.bind("SUPER + L", hl.dsp.exec_cmd("~/.config/hypr/scripts/lock.sh"), { description = "Lock" })

-- Logout menu
hl.bind("SUPER + ESCAPE", hl.dsp.exec_cmd("qs ipc call power toggle lock || ~/.config/hypr/scripts/wlogout.sh"), { description = "Power menu" })

-- Quick settings and notifications
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("qs ipc call popout toggle panel || swaync-client -t -sw"), { description = "Quick settings and notifications" })

-- Hide or show the bar
hl.bind("CTRL + ESCAPE", hl.dsp.exec_cmd("qs ipc call bar toggle || killall waybar || waybar"), { description = "Hide or show the bar" })

-- Caffeine: keep screen awake (blocks idle actions until toggled back)
hl.bind(mainMod .. " + CTRL + I", hl.dsp.exec_cmd("~/.config/hypr/scripts/caffeine.sh toggle"), { description = "Caffeine" })

-- Screen filters: night light (warm) / e-book (grayscale)
hl.bind(mainMod .. " + CTRL + N", hl.dsp.exec_cmd("~/.config/hypr/scripts/screen-filter.sh warm"), { description = "Night light" })
hl.bind(mainMod .. " + CTRL + G", hl.dsp.exec_cmd("~/.config/hypr/scripts/screen-filter.sh grayscale"), { description = "E-book mode" })

-- Screen zoom (accessibility / presentations)
hl.bind(mainMod .. " + CTRL + Z", function()
    local zoom = hl.get_config("cursor.zoom_factor") or 1
    hl.config({ cursor = { zoom_factor = zoom + 1 } })
end, { description = "Zoom in" })
hl.bind(mainMod .. " + CTRL + ALT + Z", function()
    hl.config({ cursor = { zoom_factor = 1 } })
end, { description = "Reset zoom" })

-- Screenshots
hl.bind("SUPER + Print",         hl.dsp.exec_cmd("grimblast save area - | swappy -f -"), { description = "Capture area" })
hl.bind("SUPER + SHIFT + Print", hl.dsp.exec_cmd("grimblast save screen - | swappy -f -"), { description = "Capture screen" })
hl.bind("Print",                 hl.dsp.exec_cmd("grimblast save active - | swappy -f -"), { description = "Capture window" })

-- OCR: select area, extract text to clipboard
hl.bind("SUPER + CTRL + Print", hl.dsp.exec_cmd("~/.config/hypr/scripts/ocr.sh"), { description = "Copy text from the screen" })

-- Volume and Media Control (Quickshell shows the popup)
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("~/.config/hypr/scripts/volume.sh up"), { locked = true, repeating = true, description = "Volume up" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("~/.config/hypr/scripts/volume.sh down"), { locked = true, repeating = true, description = "Volume down" })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("~/.config/hypr/scripts/volume.sh mic-mute"), { locked = true, description = "Mute microphone" })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("~/.config/hypr/scripts/volume.sh mute"), { locked = true, description = "Mute" })
hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Play or pause" })
hl.bind("XF86AudioPause",       hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",        hl.dsp.exec_cmd("playerctl next"), { locked = true, description = "Next track" })
hl.bind("XF86AudioPrev",        hl.dsp.exec_cmd("playerctl previous"), { locked = true, description = "Previous track" })

-- Screen brightness (laptop panel; external monitors follow over DDC/CI)
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("~/.config/waybar/scripts/brightness.sh up"), { locked = true, repeating = true, description = "Brightness up" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("~/.config/waybar/scripts/brightness.sh down"), { locked = true, repeating = true, description = "Brightness down" })

-- Lid: clamshell with external monitor, otherwise logind hibernates
hl.bind("switch:on:Lid Switch",  hl.dsp.exec_cmd("~/.config/hypr/scripts/lid.sh close"), { locked = true })
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd("~/.config/hypr/scripts/lid.sh open"),  { locked = true })
