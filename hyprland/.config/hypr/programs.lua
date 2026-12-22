-- Shared program definitions, required by hyprland.lua and keybinds.lua

return {
    terminal    = "kitty",
    fileManager = "thunar",
    menu        = "qs ipc call menu toggle apps || ~/.config/rofi/launchers/launcher.sh",
    browser     = "google-chrome-stable --enable-features=UseOzonePlatform --ozone-platform=wayland",
    notes       = "obsidian",
    editor      = "opencode",
    editorAlt   = "subl",
    colorPicker = "hyprpicker",
    calculator  = "qalculate-gtk",
}
