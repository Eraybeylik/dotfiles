<div align="center">

# 🐧 xera's dotfiles

**Arch Linux · Hyprland · Matugen Dynamic Theming · Nvidia**

Personal Wayland desktop setup — wallpaper-driven Material You theming across every app, a Lua-configured Hyprland, and a one-shot install script that rebuilds the whole machine from a fresh Arch install.

[![Arch Linux](https://img.shields.io/badge/OS-Arch%20Linux-1793D1?logo=arch-linux&logoColor=white)](https://archlinux.org)
[![Hyprland](https://img.shields.io/badge/WM-Hyprland-58E1FF?logo=wayland&logoColor=white)](https://hyprland.org)
[![Matugen](https://img.shields.io/badge/Theming-Matugen-8ab4f8)](https://github.com/InioX/matugen)
[![Shell](https://img.shields.io/badge/Shell-Zsh%20%2B%20Zinit-89e051)](https://zsh.org)
[![Last Commit](https://img.shields.io/github/last-commit/Eraybeylik/dotfiles)](https://github.com/Eraybeylik/dotfiles/commits/main)

<img src="assets/screenshot.png" alt="Desktop screenshot" width="100%">

</div>

---

## ✨ Highlights

- **Wallpaper → theme, everywhere.** Matugen extracts a Material You palette from the active wallpaper and regenerates GTK, Kitty, Rofi, Waybar, swaync, wlogout, hyprlock, the SDDM login screen, starship, and an Obsidian snippet in one pass.
- **Hyprland in Lua.** `hyprland.lua` / `keybinds.lua` / `programs.lua` use Hyprland's native Lua config (0.55+) instead of raw `hyprland.conf` — real variables, loops, and shared program definitions.
- **One-key system menu.** `SUPER + SPACE` opens a Rofi menu for capture, style, toggles and power — with a live, searchable keybind cheatsheet (`SUPER + K`) generated straight from `keybinds.lua`.
- **Sharp glass desktop.** Square 1px-bordered windows, blurred translucent bar/launcher/notifications, and a terminal whose opacity adapts to the wallpaper (`kitty-opacity.sh` keeps text at WCAG 4.5:1). Bar, Kitty, Rofi, swaync, wlogout and hyprlock glass are tinted from the wallpaper's primary colour, so every wallpaper change visibly recolours them.
- **Two Waybar themes.** `tty` (default) is an airy three-zone bar — workspaces + window title, centered clock, icon status on the right (VPN shows only while a tunnel is up). `pills` is the older grouped-pill bar with hover drawers, app icons, now-playing and update counts. Switch with `waybarSelect.sh`.
- **Laptop-aware.** Clamshell mode when docked, a caffeine toggle to hold off idle/lock, a staged `hypridle` (lock → screen off → suspend, on battery only), automatic power profile (balanced, power-saver on battery ≤30%), and brightness synced to external monitors over DDC/CI.
- **Reproducible.** `install.sh` takes a bare Arch install to a fully themed Hyprland desktop: packages, AUR, services, dotfiles, shell — no manual steps beyond partitioning/base install.
- **Fast shell.** Zsh + Zinit in turbo mode, cached tool init, `zsh-vi-mode`, fzf-tab completion, autosuggestions, syntax highlighting, Atuin history (Ctrl+R), direnv, Yazi (`y`), delta for git.

## 📦 Components

| Config | Description |
|---|---|
| `hyprland` | Compositor, keybinds, hypridle, hyprlock (Lua config) |
| `waybar` | Status bar — `tty` (default) and `pills` themes |
| `kitty` | Terminal emulator (wallpaper-adaptive opacity) |
| `rofi` | Application launcher |
| `swaync` | Notification center |
| `wlogout` | Logout menu |
| `matugen` | Dynamic color generation from wallpaper |
| `fastfetch` | System info display |
| `btop` | System monitor |
| `starship` | Shell prompt |
| `zsh` | Shell, Zinit plugins, aliases |
| `tmux` | Terminal multiplexer |
| `nvim` | Neovim (LazyVim) |
| `waypaper` | Wallpaper manager GUI |
| `awww` | Wallpaper switcher with transitions |

## 🚀 Installation

> Assumes a base Arch Linux install with a non-root sudo user already booted (e.g. via `archinstall`). The script handles everything from there — it refuses to run as root.

```bash
# 1. Clone the repo
git clone https://github.com/Eraybeylik/dotfiles.git

# 2. Run the install script
cd ~/.dotfiles
chmod +x install.sh
./install.sh

# 3. Reboot
sudo reboot
```

`install.sh` will:

1. Update the system and install `yay`
2. Install all pacman + AUR packages (Hyprland, GTK stack, Nvidia drivers, dev tools, apps)
3. Bootstrap `uv` and `opencode` via their official installers
4. Enable services (NetworkManager, Bluetooth, power-profiles-daemon, Docker, SDDM, PipeWire) and load `i2c-dev` for external-monitor brightness
5. Apply GTK/GSettings/XDG fixes
6. Clone (or update) this repo, symlink every package with `stow`, and install `reboot-to-windows` (root-owned copy + validated sudoers rule), and wire the SilentSDDM login theme to Matugen
7. Set Zsh as the default shell
8. Run a final check for every tool it just installed

## ⌨️ Keybindings

<details>
<summary><strong>Applications</strong></summary>

| Keybind | Action |
|---|---|
| `SUPER + RETURN` | Terminal (Kitty) |
| `SUPER + W` | Browser (Google Chrome) |
| `SUPER + O` | Notes (Obsidian) |
| `SUPER + C` | Editor (opencode) |
| `SUPER + SHIFT + C` | Editor (Sublime Text) |
| `SUPER + E` | File Manager (Thunar) |
| `SUPER + R` | Launcher (Rofi) |
| `SUPER + TAB` | Window switcher (Rofi, same glass style) |
| `SUPER + SHIFT + R` | Rofi launcher style changer |
| `SUPER + I` | Web search (Rofi) |
| `SUPER + A` | Webapp launcher (sites as `chrome --app` windows) |
| `SUPER + SPACE` | System menu (capture / style / toggle / power) |
| `SUPER + K` | Keybind cheatsheet (Rofi, searchable) |

</details>

<details>
<summary><strong>Window management</strong></summary>

| Keybind | Action |
|---|---|
| `SUPER + Q` | Kill active window |
| `SUPER + M` | Exit Hyprland |
| `SUPER + F` | Toggle floating |
| `SUPER + SHIFT + F` | Fullscreen |

</details>

<details>
<summary><strong>Focus &amp; move windows</strong></summary>

| Keybind | Action |
|---|---|
| `SUPER + ←/→/↑/↓` | Move focus |
| `SUPER + SHIFT + ←/→/↑/↓` | Move window |

</details>

<details>
<summary><strong>Workspaces</strong></summary>

| Keybind | Action |
|---|---|
| `SUPER + 1-9` | Switch to workspace 1–9 |
| `SUPER + 0` | Switch to workspace 10 |
| `SUPER + SHIFT + 1-9` | Move window to workspace 1–9 |
| `SUPER + SHIFT + 0` | Move window to workspace 10 |
| `SUPER + S` | Toggle special workspace |
| `SUPER + SHIFT + S` | Move window to special workspace |
| `SUPER + Mouse Up/Down` | Next / previous workspace |
| `SUPER + LMB` | Move window (drag) |
| `SUPER + RMB` | Resize window (drag) |

</details>

<details>
<summary><strong>Utilities</strong></summary>

| Keybind | Action |
|---|---|
| `SUPER + V` | Clipboard history (cliphist + Rofi) |
| `SUPER + SHIFT + W` | Wallpaper picker |
| `SUPER + P` | Color picker (hyprpicker) |
| `SUPER + L` | Lock screen (hyprlock) |
| `SUPER + ESCAPE` | Logout menu (wlogout) |
| `CTRL + ESCAPE` | Toggle Waybar |
| `SUPER + SHIFT + B` | Waybar theme selector |
| `SUPER + CTRL + I` | Caffeine toggle (hold off idle/lock) |
| `SUPER + CTRL + N` | Night light toggle (warm yellow screen filter) |
| `SUPER + CTRL + G` | E-book mode toggle (grayscale screen filter) |
| `SUPER + CTRL + Z` / `SUPER + CTRL + ALT + Z` | Screen zoom in / reset |
| `Lid close` / `Lid open` | Clamshell mode when an external monitor is attached |

</details>

<details>
<summary><strong>Screenshots &amp; OCR</strong></summary>

| Keybind | Action |
|---|---|
| `SUPER + Print` | Select region → edit with Swappy |
| `SUPER + SHIFT + Print` | Full screen → edit with Swappy |
| `Print` | Active window → edit with Swappy |
| `SUPER + CTRL + Print` | Select region → OCR text (Tesseract) to clipboard |

</details>

<details>
<summary><strong>Volume, media &amp; brightness</strong></summary>

| Keybind | Action |
|---|---|
| `XF86AudioRaiseVolume` / `XF86AudioLowerVolume` | Volume ±5% |
| `XF86AudioMute` | Toggle mute |
| `XF86AudioMicMute` | Mute microphone |
| `XF86AudioPlay` / `XF86AudioPause` | Play / Pause |
| `XF86AudioNext` / `XF86AudioPrev` | Next / previous track |
| `XF86MonBrightnessUp` / `XF86MonBrightnessDown` | Brightness ±5% |

</details>

## 🧩 Scripts

Everything in `hyprland/.config/hypr/scripts/` and `rofi/.config/rofi/scripts/`, all invoked from keybinds or the system menu:

| Script | Purpose |
|---|---|
| `sysmenu.sh` | Rofi system menu — Capture / Style / Toggle / System (incl. reboot to Windows / BIOS) / Keybinds / Webapps |
| `keybinds-cheatsheet.sh` | Parses `keybinds.lua` live and shows a searchable Rofi list |
| `caffeine.sh` | Toggles `hypridle` on/off, reports status to Waybar |
| `screen-filter.sh` | Toggles full-screen shaders: `warm` (night light) / `grayscale` (e-book), reports status to Waybar |
| `lid.sh` | Clamshell mode — disables the internal panel on lid close only if an external monitor is active |
| `power-auto.sh` | Balanced by default, power-saver on battery at ≤30%, back to balanced when plugged in or above 35%; a manual pick sticks until the next transition. Critical "plug in" notification at ≤10% |
| `ocr.sh` | Region select → Tesseract (tur+eng) → clipboard |
| `wallSelect.sh` | Wallpaper picker with a resized-thumbnail cache, feeds Matugen |
| `matugenMagick.sh` | Regenerates Rofi preview images and the GTK theme, then runs `kitty-opacity.sh` and `sddm-sync.sh`, after a wallpaper change |
| `kitty-opacity.sh` | Measures the wallpaper's bright regions and writes the lowest `background_opacity` (0.40–0.80) that keeps Kitty text at ≥4.5:1 contrast into `kitty/opacity.conf` |
| `sddm-sync.sh` | Copies the Matugen SDDM config + a 1080p wallpaper to `/var/lib/silent-matugen` for the login screen (called by `matugenMagick.sh`) |
| `waybarSelect.sh` | Waybar theme switcher |
| `webapp.sh` (rofi) | Opens a site from `rofi/webapps.list` as its own `chrome --app` window |

## 📊 Waybar

Default `tty` theme:

```
[workspaces][window title]            [clock + date]            [media · cpu · mem · wifi · vpn · volume · battery | filters · caffeine · profile · notifications · tray]
```

The `pills` theme (below) is kept in `themes/pills`:

```
[launcher][workspaces + app icons][updates · weather · color picker]   [now playing][notifications][battery]   [cpu ▸ ram · temp · gpu][wifi · bt][volume ▸ mic · brightness][profile · caffeine][date][time][tray]
```

`▸` groups are drawers: hover to slide out the rest. Scripts live in `waybar/.config/waybar/scripts/`:

| Script / module | Behavior |
|---|---|
| `updates.sh` | Repo + AUR update count (`checkupdates`, `yay -Qua`), hidden when up to date, package list in tooltip |
| `media.sh` | Now playing for any MPRIS player, cleaned 22-char title, hidden when stopped. Click play/pause, scroll next/prev, right click opens the swaync media panel; hover shows ⏮ ⏯ ⏭ |
| `gpu.sh` | NVIDIA usage / temp / VRAM; checks runtime PM first so polling never wakes a suspended dGPU |
| `brightness.sh` | Scroll changes the laptop panel; external monitors follow over DDC/CI (`ddcutil`) after a short debounce |
| `Weather.py` | wttr.in with retry on startup, keyword-matched icons |
| workspaces | Only occupied + active workspaces, each with Nerd Font app logos (`window-rewrite`) |
| clock | Calendar with week numbers (scroll months, right click year view); time tooltip shows world clocks |
| network | Tooltip with IP and ↓/↑ speed; right click toggles the speed inline |
| power-profiles-daemon | Click to cycle performance / balanced / power-saver |

## 🎨 Theming pipeline

Changing the wallpaper (via `waypaper`, the Rofi wallpaper picker, or `wallSelect.sh`) triggers Matugen, which reads `matugen/.config/matugen/config.toml` and regenerates every downstream template in one run:

```
wallpaper ──▶ matugen ──▶ GTK 3/4 · Kitty · Rofi · Waybar · swaync · wlogout · hyprlock · SDDM · starship · Obsidian
```

**Login screen.** SDDM uses the [SilentSDDM](https://github.com/uiriansan/SilentSDDM) theme (AUR `sddm-silent-theme`). The greeter runs as the `sddm` user and can't read `$HOME`, so `sddm-sync.sh` copies the rendered config and wallpaper into the user-owned `/var/lib/silent-matugen`; `system/sddm/setup-sddm-theme.sh` (run once with sudo) creates that dir, installs `/etc/sddm.conf.d/10-silent-theme.conf`, and symlinks the theme's `configs/matugen.conf` and `backgrounds/matugen.jpg` to it. Only data lives there, never QML. Preview without logging out: `cd /usr/share/sddm/themes/silent && ./test.sh`.

Colors land as Hyprland Lua variables too (`hyprland/.config/hypr/matugen/colors.lua`), so window borders, shadows, and glow follow the palette without a reload.

## 🐉 Kali VM (i3)

The same look on a Kali VM (virt-manager / QEMU, Spice): sharp 1px borders, gaps, translucent terminal, thin bar. Packages: `i3`, `polybar`, `picom`, `rofi`, `feh`, `dunst`, `qterminal`, `spice-vdagent`, `starship`, `eza`, `bat`, `fzf`, `zoxide`, `atuin`, `direnv`, `fd-find`, GeistMono Nerd Font.

```bash
git clone --depth 1 --filter=blob:none --sparse https://github.com/Eraybeylik/dotfiles.git ~/.dotfiles
cd ~/.dotfiles && git sparse-checkout set i3 polybar picom rofi qterminal zsh starship
mv ~/.zshrc ~/.zshrc.bak && stow i3 polybar picom rofi qterminal zsh starship
mkdir -p ~/.local/bin && ln -s /usr/bin/batcat ~/.local/bin/bat && ln -s /usr/bin/fdfind ~/.local/bin/fd
qterminal            # run once, close, then:  qterminal-apply
```

Notes:
- `Super+Enter` opens QTerminal (its native shortcuts: `Ctrl+Shift+D` split below, `Ctrl+Shift+R` split right, `Ctrl+Shift+T` tab). It beat kitty in the VM: no 3D means software OpenGL, which doubled typing latency (32 vs 16 ms at 1080p). `kitty/kali.conf` and `kitty-vm` stay for a VM with real virgl.
- The VM boots at 1280x800: i3 forces 1920x1080 and re-sets the wallpaper afterwards. To fix it at the source, add `<resolution x='1920' y='1080'/>` inside the `<video><model type='virtio'>` block of the libvirt XML and do a full shutdown/start.
- `i3-msg reload` does not re-run `exec_always`; use `restart`.

## 🙏 Credits

Some ideas here were ported from other projects and adapted to this stack (own Lua/bash implementations, not copied code):

- [omarchy](https://github.com/basecamp/omarchy) (MIT) — inspiration for the system menu, keybind cheatsheet, clamshell mode, caffeine toggle, and full environment import on session start.
- [gh0stzk](https://github.com/gh0stzk) — original `wallSelect.sh` wallpaper picker.
- [The HyDE Project](https://github.com/HyDE-Project/HyDE) — base Rofi launcher styles under `rofi/launchers/`.

## 📄 License

Personal configuration files, shared as-is for reference. No warranty — read before you `stow`.
