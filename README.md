<div align="center">

# 🐧 xera's dotfiles

**One look, two desktops:** Arch Linux · Hyprland on bare metal, and Kali Linux · i3 inside a VM.

Rounded glass windows, a floating bar, and one fixed high-contrast palette. Everything is managed with GNU Stow, and the Arch side rebuilds from a fresh install with one script.

[![Arch Linux](https://img.shields.io/badge/Arch-Hyprland-1793D1?logo=arch-linux&logoColor=white)](#-part-i--arch--hyprland)
[![Kali Linux](https://img.shields.io/badge/Kali-i3-557C94?logo=kalilinux&logoColor=white)](#-part-ii--kali--i3-vm)
[![Matugen](https://img.shields.io/badge/Theming-Matugen-8ab4f8)](https://github.com/InioX/matugen)
[![Shell](https://img.shields.io/badge/Shell-Zsh%20%2B%20Starship-89e051)](https://zsh.org)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
[![Last Commit](https://img.shields.io/github/last-commit/Eraybeylik/dotfiles)](https://github.com/Eraybeylik/dotfiles/commits/main)

<img src="assets/screenshots/hyprland-desktop.webp" alt="Arch + Hyprland desktop: three blurred Kitty windows over the wallpaper, floating Waybar on top" width="100%">

</div>

---

## 📑 Contents

- [Overview](#-overview)
- [Screenshots](#-screenshots)
- [Repository layout](#-repository-layout)
- [**Part I · Arch + Hyprland**](#-part-i--arch--hyprland) — [install](#installation) · [look and feel](#look-and-feel) · [theming](#theming-pipeline) · [keybindings](#keybindings) · [scripts](#scripts) · [Waybar](#waybar) · [shell](#shell) · [laptop](#laptop-behaviour)
- [**Part II · Kali + i3 (VM)**](#-part-ii--kali--i3-vm) — [host setup](#host-setup-virt-manager) · [install](#installation-1) · [config map](#configuration-map) · [keybindings](#i3-keybindings) · [terminal](#terminal-qterminal) · [no compositor](#no-compositor) · [troubleshooting](#troubleshooting)
- [Before you stow](#-before-you-stow) · [Wallpapers](#-wallpapers) · [Credits](#-credits) · [License](#-license)

---

## 🧭 Overview

The two setups share one visual language, but they are built for very different machines.

| | **Arch · Hyprland** | **Kali · i3** |
|---|---|---|
| Runs on | Laptop, bare metal (Nvidia, 2 monitors) | VM (QEMU/KVM, virt-manager, Spice, **no 3D**) |
| Display server | Wayland | X11 |
| Window manager | Hyprland, configured in **Lua** | i3 (gaps built in) |
| Bar | Waybar | Polybar |
| Compositor effects | Hyprland: blur, glow, dim, animations | None on purpose: typing latency drops from 29 ms to 16 ms |
| Launcher | Rofi (Wayland build) + window switcher | Rofi + window switcher |
| Terminal | Kitty, blurred dark glass | QTerminal, Qt palette via `qt6ct` |
| Notifications | swaync | dunst |
| Lock / login | hyprlock, SilentSDDM (themed) | Kali's default |
| Theme source | One fixed palette (`matugen/palette.json`), rendered by **Matugen** | Static copy of the same palette |
| Install | `install.sh` (one command) | A few `stow` commands, see [Part II](#installation-1) |

**Why two stacks?** Hyprland needs a real GPU and Wayland, which a VM with no 3D acceleration cannot give. The Kali side keeps the same keybindings, colours, fonts and prompt, but swaps every piece that depends on the GPU for something that stays fast in software rendering. The measurements behind those choices are in [Part II](#terminal-qterminal).

## 📸 Screenshots

### Arch · Hyprland

| | |
|---|---|
| <img src="assets/screenshots/hyprland-launcher.webp" alt="Rofi launcher with glass background"> | <img src="assets/screenshots/hyprland-sysmenu.webp" alt="System menu"> |
| **Launcher** (`SUPER + R`): blurred glass | **System menu** (`SUPER + SPACE`): capture, wallpaper, toggles, power |
| <img src="assets/screenshots/hyprland-keybinds.webp" alt="Searchable keybind cheatsheet"> | <img src="assets/screenshots/hyprland-notifications.webp" alt="swaync notifications"> |
| **Keybind cheatsheet** (`SUPER + K`): generated live from `keybinds.lua` | **Notifications** (swaync), the critical one for low battery |

### Kali · i3 (VM)

| | |
|---|---|
| <img src="assets/screenshots/kali-desktop.webp" alt="Kali i3 desktop with QTerminal splits"> | <img src="assets/screenshots/kali-launcher.webp" alt="Rofi launcher on Kali"> |
| **Desktop**: tiled QTerminal windows, split panes with the active one framed | **Launcher** (`Super + R`): the same Rofi theme |

> All screenshots are real captures of these configs. Terminal content is neutral demo output.

## 📂 Repository layout

Every top-level directory is a **GNU Stow package**: its contents mirror `$HOME`, so `stow hyprland` links `hyprland/.config/hypr/…` to `~/.config/hypr/…`. Packages are independent, install only what you need.

```
~/.dotfiles
├── LICENSE                 GPL-3.0
├── THIRD_PARTY.md         Sources and licences of third-party parts
├── LICENSES/               Licence texts of bundled third-party works (MIT)
├── install.sh              Arch bootstrap: packages, services, stow, shell (Arch only)
├── system/                 Root-level pieces (installed by install.sh with sudo)
│   ├── reboot-to-windows   UEFI BootNext helper behind the system menu
│   └── sddm/               SilentSDDM drop-in + setup script
├── assets/screenshots/     Images used by this README
├── wallpapers/             76 wallpapers (see Wallpapers below)
│
│   ── used by both setups (Kali uses zsh, starship, rofi) ──
├── zsh/                    .zshrc, aliases (Zinit, fzf, atuin, zoxide, direnv)
├── starship/               Prompt (generated from a Matugen template)
├── rofi/                   Launcher, window switcher, menus (all built on applets/menu.rasi), scripts
├── kitty/                  Kitty (Arch) + kali.conf (VM overrides, unused by default)
├── nvim/  btop/  fastfetch/  gtk-3.0/  gtk-4.0/   (Arch)
│
│   ── Arch · Hyprland only ──
├── hyprland/               hyprland.lua, keybinds.lua, programs.lua, hypridle, hyprlock, scripts/
├── waybar/                 Bar: config, style, scripts/
├── qtct/                   Qt 5 / Qt 6 palette
├── swaync/  swayosd/  wlogout/   Notification center, volume/brightness popup, logout menu
├── matugen/                palette.json, config.toml + templates/ (one palette → every app)
│
│   ── Kali · i3 only ──
├── i3/                     i3 config, scripts/ (screenshot, lock, keybind list, exit), kitty-vm wrapper
├── dunst/  flameshot/      Notification cards, screenshot tool settings
├── polybar/                config.ini, launch.sh, vpn.sh
└── qterminal/              Colour scheme, qt6ct palette, qterminal-apply
```

---

# 🗻 Part I · Arch + Hyprland

Personal Wayland desktop: one fixed palette across every app, a Lua-configured Hyprland, and a one-shot install script that rebuilds the whole machine from a fresh Arch install.

<div align="center">
<img src="assets/screenshots/hyprland-desktop.webp" alt="Hyprland desktop" width="85%">
</div>

## Highlights

- **One palette, everywhere.** `matugen/palette.json` is rendered into GTK, Qt, Kitty, Rofi, Waybar, swaync, wlogout, hyprlock, the SDDM login screen, starship, and an Obsidian snippet in one pass. Any wallpaper works, because wallpapers never touch the colours.
- **Hyprland in Lua.** `hyprland.lua` / `keybinds.lua` / `programs.lua` use Hyprland's native Lua config (0.55+) instead of raw `hyprland.conf`: real variables, loops, and shared program definitions.
- **Modern glass desktop.** Rounded windows with a thin blue-violet border and a neutral shadow, a floating translucent bar, matching launcher, menus and notifications, calm `popin` animations, and a dense blurred terminal that stays readable on every wallpaper.
- **One-key system menu.** `SUPER + SPACE` opens a Rofi menu for capture, wallpaper, toggles and power, with a live searchable keybind cheatsheet (`SUPER + K`) generated from `keybinds.lua`.
- **Airy floating bar.** Three zones, icon status, and a calendar one click away on the clock.
- **Laptop-aware.** Clamshell mode when docked, a caffeine toggle, a staged `hypridle` (lock, screen off, hibernate on battery only), automatic power profile, and brightness synced to external monitors over DDC/CI.
- **Reproducible.** `install.sh` takes a bare Arch install to the full desktop: packages, AUR, services, dotfiles, shell.
- **Fast shell.** Zsh + Zinit in turbo mode, cached tool init, `zsh-vi-mode`, fzf-tab, autosuggestions, Atuin history, direnv, Yazi, delta for git.

## Components

| Config | Purpose |
|---|---|
| `hyprland` | Compositor, keybinds, hypridle, hyprlock, helper scripts (Lua config) |
| `waybar` | Status bar and its helper scripts |
| `kitty` | Terminal, dark glass with fixed ANSI colours |
| `rofi` | Launcher, window switcher, clipboard, wallpaper and system menus; one base theme (`applets/menu.rasi`) |
| `swaync` | Notification center and notification popups |
| `swayosd` | Volume and brightness popup |
| `qtct` | Qt 5 / Qt 6 apps: Fusion style with the shared palette |
| `wlogout` | Logout / power menu |
| `matugen` | Theme: `palette.json`, `config.toml` plus one template per app |
| `starship` | Prompt: path on the left, git / duration / clock on the right |
| `zsh` | Shell, Zinit plugins, aliases |
| `nvim` (LazyVim), `btop`, `fastfetch`, `gtk-3.0`, `gtk-4.0` | Supporting configs |
| `wallpapers` | Image library used by the picker |

## Installation

> Assumes a base Arch Linux install with a non-root sudo user already booted (e.g. via `archinstall`). The script handles everything from there and refuses to run as root.

```bash
# 1. Clone into ~/.dotfiles (the script expects this path)
git clone https://github.com/Eraybeylik/dotfiles.git ~/.dotfiles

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
3. Bootstrap `uv` and `opencode` via their official installers (`curl | sh`, read them first if you care)
4. Enable services (NetworkManager, Bluetooth, power-profiles-daemon, Docker, libvirt, SDDM, PipeWire) and load `i2c-dev` for external-monitor brightness
5. Apply GTK/GSettings/XDG fixes
6. Clone (or update) this repo, symlink every package with `stow`, install `reboot-to-windows` (root-owned copy with a validated sudoers rule), and wire the SilentSDDM theme to Matugen
7. Set Zsh as the default shell
8. Run a final check for every tool it just installed

The stow list used by the script: `btop fastfetch gtk-3.0 gtk-4.0 hyprland kitty matugen nvim qtct rofi starship swaync swayosd wallpapers waybar wlogout zsh`. The Kali-only packages (`i3`, `polybar`, `qterminal`, `dunst`, `flameshot`) are deliberately not in it.

**Hibernate needs one manual step.** The idle setup hibernates on battery (suspend breaks the NVIDIA driver on this laptop), and the script does not touch your bootloader. Create a swapfile at least as large as your RAM, add `resume=UUID=<root partition> resume_offset=<offset>` to the kernel command line (`sudo filefrag -v /swapfile | awk '$1=="0:"{print $4}'` prints the offset on ext4), put `resume` after `block` in the `HOOKS` of `/etc/mkinitcpio.conf`, then run `sudo mkinitcpio -P` and regenerate the GRUB config.

**Manual alternative** (skip the script, keep your own packages): install the dependencies yourself, then `cd ~/.dotfiles && stow hyprland waybar rofi kitty matugen …` for just the packages you want. `stow` refuses to overwrite existing files, so move your old configs away first.

## Look and feel

All of it lives in `hyprland/.config/hypr/hyprland.lua`:

| Piece | Setting |
|---|---|
| Windows | `rounding = 12`, `border_size = 2`, `gaps_in = 5`, `gaps_out = 10` |
| Border / shadow | Gradient border from the palette (`matugen/colors.lua`, falls back to static colours), neutral black shadow, no glow |
| Depth | `dim_inactive` at 10%, so the focused window stands out |
| Blur | Size 6, 3 passes, `brightness 0.85`, light vibrancy; motion blur off (it caused stutter) |
| Glass layers | A `layer_rule` blurs `waybar`, `rofi` and `wlogout`; `swaync` and `swayosd` (GTK 4) request blur in their CSS |
| Terminal | Blurred like every other window; opacity comes from Kitty itself (`background_opacity 0.88`) |
| Animations | Soft `popin 94%` for windows, `fade` for workspaces, calm layer slides |
| Cursor / icons / fonts | Capitaine cursors (32), Papirus-Dark icons, `adw-gtk3-dark`, GeistMono Nerd Font |

**Readable terminal.** Background and ANSI colours are fixed (`matugen/templates/kitty-colors.conf`), so red, green and yellow keep their meaning and no wallpaper can wash the text out. Lower or raise the opacity live with `Ctrl+Shift+P` / `Ctrl+Shift+O`.

## Theming pipeline

Colours live in one file, `matugen/.config/matugen/palette.json`. After editing it (or a template), run `apply-theme.sh`; Matugen reads `config.toml` and regenerates every wired template in one pass:

```
palette.json ──▶ apply-theme.sh ──▶ matugen ──▶ GTK 3/4 · Qt 5/6 · Kitty · Rofi · Waybar · swaync · wlogout · hyprlock · SDDM · starship · Obsidian
                 └─ post hooks: reload Kitty (SIGUSR1) · Waybar (SIGUSR2) · swaync CSS · hyprctl reload
wallpaper    ──▶ apply-wallpaper.sh ──▶ lock screen image · sddm-sync.sh (no colours)
```

- **Neutral glass.** The bar, Kitty, Rofi, swaync, wlogout and hyprlock backgrounds all use the same near-black (`#111318`) plus an alpha; only accents are coloured.
- **Login screen.** SDDM uses [SilentSDDM](https://github.com/uiriansan/SilentSDDM) (AUR `sddm-silent-theme`). The greeter runs as the `sddm` user and cannot read `$HOME`, so `sddm-sync.sh` copies the rendered config and wallpaper into the user-owned `/var/lib/silent-matugen`; `system/sddm/setup-sddm-theme.sh` (run once with sudo) creates that directory, installs `/etc/sddm.conf.d/10-silent-theme.conf`, and links the theme's `configs/matugen.conf` and `backgrounds/matugen.jpg` to it. Only data lives there, never QML. Preview without logging out: `cd /usr/share/sddm/themes/silent && ./test.sh`.

## Keybindings

The full list is always one keypress away (`SUPER + K`), generated from `keybinds.lua`. The main ones:

<details>
<summary><strong>Applications</strong></summary>

| Keybind | Action |
|---|---|
| `SUPER + RETURN` | Terminal (Kitty) |
| `SUPER + W` | Browser (Google Chrome) |
| `SUPER + O` | Notes (Obsidian) |
| `SUPER + C` | Editor (opencode) |
| `SUPER + SHIFT + C` | Editor (Sublime Text) |
| `SUPER + E` | File manager (Thunar) |
| `SUPER + R` | Launcher (Rofi) |
| `SUPER + TAB` | Window switcher (Rofi, same glass style) |
| `SUPER + I` | Web search: type to search Google, or pick a site |
| `SUPER + A` | Webapp launcher (sites as `chrome --app` windows) |
| `SUPER + SPACE` | System menu (capture / wallpaper / toggle / power) |
| `SUPER + K` | Keybind cheatsheet (Rofi, searchable) |

</details>

<details>
<summary><strong>Window management, focus and workspaces</strong></summary>

| Keybind | Action |
|---|---|
| `SUPER + Q` | Kill active window |
| `SUPER + M` | Log out (asks first) |
| `SUPER + F` / `SUPER + SHIFT + F` | Toggle floating / fullscreen |
| `SUPER + ←/→/↑/↓` | Move focus |
| `SUPER + SHIFT + ←/→/↑/↓` | Move window |
| `SUPER + CTRL + ←/→/↑/↓` | Resize window |
| `SUPER + CTRL + SHIFT + ←/→` | Send window to the other monitor |
| `SUPER + J` | Flip the split: side by side / stacked |
| `SUPER + 1-9`, `SUPER + 0` | Switch to workspace 1–10 |
| `SUPER + SHIFT + 1-9`, `SUPER + SHIFT + 0` | Move window to workspace 1–10 |
| `SUPER + S` / `SUPER + SHIFT + S` | Toggle special workspace / move window to it |
| `SUPER + Mouse Up/Down` | Next / previous workspace |
| `SUPER + LMB` / `SUPER + RMB` | Move / resize window (drag) |

</details>

<details>
<summary><strong>Utilities</strong></summary>

| Keybind | Action |
|---|---|
| `SUPER + V` | Clipboard history (cliphist + Rofi); `Ctrl+Del` deletes an entry, `Alt+Del` wipes all |
| `SUPER + SHIFT + W` | Wallpaper picker |
| `SUPER + P` | Colour picker (hyprpicker) |
| `SUPER + L` | Lock screen (hyprlock) |
| `SUPER + ESCAPE` | Logout menu (wlogout) |
| `CTRL + ESCAPE` | Toggle Waybar |
| `SUPER + CTRL + I` | Caffeine toggle (hold off idle/lock) |
| `SUPER + CTRL + N` | Night light (warm screen filter) |
| `SUPER + CTRL + G` | E-book mode (grayscale screen filter) |
| `SUPER + CTRL + Z` / `+ ALT + Z` | Screen zoom in / reset |
| Lid close / open | Clamshell mode when an external monitor is attached |

</details>

<details>
<summary><strong>Terminal (Kitty)</strong></summary>

| Keybind | Action |
|---|---|
| `Ctrl + Shift + D` | Split below |
| `Ctrl + Shift + R` | Split right |
| `Ctrl + Shift + T` | New window |
| `Ctrl + D` | Close the pane (the shell exits on an empty line; with text on the line it works as before) |
| `Ctrl + Shift + W` | Close the pane |
| `Alt + ←/→/↑/↓` (or `Ctrl + Shift + ←/→/↑/↓`) | Move between panes |
| `Ctrl + Shift + F5` | Reload the config |
| `Ctrl + Shift + P` / `O` | Terminal opacity down / up |
| `Shift + PageUp` / `PageDown` | Scroll the terminal (plain PageUp/PageDown go to the program) |

The active pane has a bright frame in the palette's primary colour and the other panes get a dark frame and dimmed text (`window_border_width`, `inactive_text_alpha`). The same keys work in QTerminal on the Kali side, so the muscle memory carries over. `Ctrl + D` needs the small widget in `zsh/.zshrc`: `zsh-vi-mode` binds it to `list-choices`, which never exits.

</details>

<details>
<summary><strong>Screenshots, OCR, volume, media, brightness</strong></summary>

| Keybind | Action |
|---|---|
| `SUPER + Print` | Select region, edit with Swappy |
| `SUPER + SHIFT + Print` | Full screen, edit with Swappy |
| `Print` | Active window, edit with Swappy |
| `SUPER + CTRL + Print` | Select region, OCR to clipboard (Tesseract) |
| `XF86AudioRaiseVolume` / `LowerVolume` | Volume ±5% |
| `XF86AudioMute` / `XF86AudioMicMute` | Mute / mute microphone |
| `XF86AudioPlay` / `Pause` / `Next` / `Prev` | Media control |
| `XF86MonBrightnessUp` / `Down` | Brightness ±5%, laptop and external monitors together |

</details>

## Scripts

Everything in `hyprland/.config/hypr/scripts/` and `rofi/.config/rofi/scripts/`, invoked from keybinds or the system menu:

| Script | Purpose |
|---|---|
| `sysmenu.sh` | Rofi system menu: Capture / Wallpaper / Toggle / System (incl. reboot to Windows or BIOS) / Keybinds / Webapps |
| `keybinds-cheatsheet.sh` | Parses `keybinds.lua` live and shows a searchable Rofi list |
| `caffeine.sh` | Holds a systemd idle inhibitor (`hypridle` keeps running, so locking still works), reports status to Waybar |
| `screen-filter.sh` | Full-screen shaders: `warm` (night light) / `grayscale` (e-book), reports status to Waybar |
| `lid.sh` | Clamshell mode: disables the internal panel on lid close only if an external monitor is active |
| `power-auto.sh` | Balanced by default, power-saver on battery at ≤30%, balanced again when plugged in or above 35%; a manual pick sticks until the next transition. Critical "plug in" notification at ≤10% |
| `ocr.sh` | Region select, Tesseract (tur+eng), clipboard |
| `wallSelect.sh`, `apply-wallpaper.sh`, `restore-wallpaper.sh` | Pick, apply and restore the wallpaper |
| `apply-theme.sh` | Renders `matugen/palette.json` into every app and reloads them |
| `sddm-sync.sh` | Copies the Matugen SDDM config and a 1080p wallpaper to `/var/lib/silent-matugen` |
| `wlogout.sh` | Logout menu launcher |
| `confirm-exit.sh` | Asks before ending the session (`SUPER + M`) |
| `webapp.sh` (rofi) | Opens a site from `rofi/webapps.list` as its own `chrome --app` window |
| `window-switcher.sh` (`rofi/.config/rofi/launchers/`) | Window switcher in the launcher's glass style |

## Waybar

Workspaces and the active window title on the left, a centred clock, icon status on the right. The VPN module appears only while a tunnel interface (`tun*` / `wg*`) is up.

```
[workspaces][window title]            [clock + date]            [media · cpu · mem · wifi · vpn · volume · battery | filters · caffeine · profile · notifications · tray]
```

Helper scripts live in `waybar/.config/waybar/scripts/`:

| Script / module | Behaviour |
|---|---|
| `updates.sh` | Repo + AUR update count (`checkupdates`, `yay -Qua`), hidden when up to date |
| `media.sh` | Now playing for any MPRIS player, cleaned title, hidden when stopped. Click play/pause, scroll next/prev |
| `brightness.sh` | Scroll changes the laptop panel; external monitors follow over DDC/CI after a short debounce |
| clock | Click toggles Google Calendar (`calendar.sh`); hover shows a month calendar (scroll months, right click for year view) |
| power-profiles-daemon | Click to cycle performance / balanced / power-saver |

## Shell

- **Zsh + Zinit** in turbo mode (plugins load after the first prompt), `zsh-vi-mode`, `fzf-tab`, `fast-syntax-highlighting`, `zsh-autosuggestions`, `zsh-you-should-use`.
- **Cached init.** `starship`, `zoxide`, `fzf`, `atuin` and `direnv` init output is cached in `~/.cache/zsh/` and refreshed when the binary changes.
- **Starship** prompt: `path ❯` on the left; git, language toolchain, command duration and clock on the right. Colours come from the palette.
- **Atuin** on `Ctrl+R`, **fzf** with `fd`/`bat` previews, **zoxide** as `cd`, **direnv**, **Yazi** (`y` changes directory on exit), **delta** as git pager.
- Aliases: `eza`, `bat`, `lazygit` (`lzg`), AUR helpers. Panes and windows come from the terminal itself (see Kitty keybindings below).

## Laptop behaviour

| Feature | How |
|---|---|
| Idle | `hypridle`: lock at 5 min, screen off at 5.5 min, **hibernate at 15 min only on battery** (skipped on AC and while caffeine is on) |
| Clamshell | `lid.sh` disables the internal panel on lid close only if an external monitor is active |
| Power profile | `power-auto.sh` (see Scripts) |
| Brightness | Laptop panel plus external monitors over DDC/CI (`ddcutil`, `i2c-dev`) |
| Reboot to Windows | UEFI `BootNext` through `system/reboot-to-windows` and a validated sudoers rule |

---

# 🐉 Part II · Kali + i3 (VM)

The same look on a Kali Linux VM used for CTFs: tiled terminals, a thin bar, solid dark windows, the same prompt and colours. It is built around one constraint: **the VM has no 3D acceleration**, so everything that depends on the GPU was replaced or tuned.

> This is only a desktop environment. Use Kali tools only against targets you own or are explicitly authorised to test (CTFs, labs, your own systems).

<div align="center">
<img src="assets/screenshots/kali-desktop.webp" alt="Kali i3 desktop" width="85%">
</div>

## Highlights

- **Same visual language.** Blue active border, gaps, dark bar and terminal, the same Rofi launcher, GeistMono Nerd Font and starship prompt.
- **Fast in software rendering.** QTerminal (16 ms key-to-screen at 1080p) instead of GPU terminals, and no compositor.
- **Terminal muscle memory kept.** `Ctrl+Shift+D` splits below, `Ctrl+Shift+R` splits right, `Ctrl+Shift+T` opens a tab, `Ctrl+D` closes a pane.
- **Active split is obvious.** A dedicated Qt palette frames only the active pane.
- **VM integration.** Clipboard sharing and resize through `spice-vdagent`; fixed 1920x1080; the OpenVPN tunnel IP (`tun0`, e.g. HTB) shows in the bar only while the tunnel is up.
- **Hyprland-style keybinds** with `Super` as the modifier.

## Host setup (virt-manager)

| Setting | Value |
|---|---|
| Display | **Spice** server (provides clipboard and auto-resize channels) |
| Video | `virtio` (virtio-vga), 3D acceleration off |
| Initial resolution | Add `<resolution x='1920' y='1080'/>` inside the `<video><model type='virtio'>` block of the libvirt XML, then do a **full shutdown and start** (a guest reboot does not re-read it) |
| Guest | Kali Linux (rolling), 4 vCPU / 8 GB RAM is plenty |

Without the `<resolution>` line the VM boots at 1280x800; the i3 config forces 1920x1080 after login either way.

## Installation

```bash
# 1. Packages
sudo apt install -y kali-desktop-i3 polybar rofi feh dunst qterminal spice-vdagent \
    flameshot xfce4-clipman i3lock-color xclip xdotool imagemagick \
    git stow starship eza bat fzf zoxide atuin direnv fd-find ripgrep firefox-esr

# 2. Font (bar, Rofi and terminal expect GeistMono Nerd Font)
mkdir -p ~/.local/share/fonts && cd /tmp
curl -LO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/GeistMono.zip
unzip -o GeistMono.zip -d ~/.local/share/fonts/GeistMono && fc-cache -f

# 3. Dotfiles: clone only what the VM needs (skips the 170 MB wallpaper folder)
git clone --depth 1 --filter=blob:none --sparse https://github.com/Eraybeylik/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
git sparse-checkout set dunst flameshot i3 polybar rofi qterminal zsh starship kitty
mv ~/.zshrc ~/.zshrc.bak                    # stow will not overwrite it
stow dunst flameshot i3 polybar rofi qterminal zsh starship

# 4. Debian names these differently from what the configs expect
mkdir -p ~/.local/bin
ln -s /usr/bin/batcat ~/.local/bin/bat
ln -s /usr/bin/fdfind ~/.local/bin/fd

# 5. QTerminal look: run it once so it creates its settings, close it, then patch them
qterminal
qterminal-apply

# 6. Pick a wallpaper (i3 sets ~/Pictures/wallpaper.* on start), then log out and choose "i3" at the login screen
mkdir -p ~/Pictures && ln -sf /usr/share/backgrounds/kali-16x9/<file> ~/Pictures/wallpaper.png
```

The first `zsh` start downloads the Zinit plugins from GitHub, so give it a few seconds.

**Packages in the VM** (versions seen): i3 4.25, polybar 3.7, rofi 2.0, QTerminal 2.4 (qtermwidget6), plus `feh`, `dunst`, `spice-vdagent`, `nm-applet`, `thunar` (from Kali's Xfce) and `firefox-esr`. `code-oss` (VS Code) is optional: `sudo apt install code-oss`.

## Configuration map

| File | What it does |
|---|---|
| `i3/.config/i3/config` | Modifier `Super`; colours; 2px borders, gaps (`inner 10`, `outer 6`, `smart_gaps`); keybinds; autostart; forces 1920x1080 and re-sets the wallpaper afterwards |
| `i3/.config/i3/scripts/` | `screenshot.sh`, `lock.sh`, `keybinds.sh`, `dropdown.sh`, `confirm-exit.sh` |
| `dunst/.config/dunst/dunstrc` | Dark notification cards, red frame for critical ones |
| `flameshot/.config/flameshot/flameshot.ini` | `useX11LegacyScreenshot`: i3 has no screenshot portal, without this Flameshot 14 never opens |
| `i3/.local/bin/kitty-vm` | Wrapper for running Kitty in the VM (X11, 2 llvmpipe threads). **Not used by default**, kept for a VM that gets real 3D |
| `polybar/.config/polybar/config.ini` | Bar: workspaces + window title, clock, cpu / mem / ip / volume / tray, VPN |
| `polybar/.config/polybar/launch.sh` | Restarts polybar (`exec_always` from i3) |
| `polybar/.config/polybar/vpn.sh` | Prints the tunnel IP, or nothing, so the VPN module hides itself; `copy` puts it on the clipboard |
| `i3/.local/bin/target` | Stores the current target for the bar and for commands |
| `qterminal/.local/share/qtermwidget6/color-schemes/Matugen.colorscheme` | Same dark background and ANSI colours as Kitty on Arch (readable tool output) |
| `qterminal/.config/qt6ct/colors/matugen.conf` | Qt palette used by QTerminal only: dark splitters, frame on the active pane |
| `qterminal/.local/bin/qterminal-apply` | Patches `qterminal.ini` (font, transparency, scheme, frame) and `qt6ct.conf`. The ini is runtime state, so it is patched, not stowed |
| `kitty/.config/kitty/kali.conf` | VM overrides for Kitty (X11, no cursor trail, low-latency repaint). Not used by default |

## i3 keybindings

`Super` is the modifier (change `set $mod Mod4` to `Mod1` for Alt if your host steals Super).

| Keybind | Action |
|---|---|
| `Super + Enter` | Terminal (QTerminal, with the Qt palette) |
| `Super + Shift + Enter` | Floating terminal: show / hide, keeps its content |
| `Super + R` / `Super + Tab` | Launcher / window switcher (Rofi) |
| `Super + W` / `E` / `C` | Browser (Firefox ESR) / file manager (Thunar) / editor (code-oss) |
| `Super + K` | Searchable list of these keys, generated from the config |
| `Super + V` | Clipboard history |
| `Super + Print` | Screenshot: select an area, annotate, `Enter` copies and saves |
| `Print` / `Super + Shift + Print` | Screenshot: active window / whole screen |
| `Super + Q` | Close window |
| `Super + F` / `Super + Shift + F` | Toggle floating / fullscreen |
| `Super + ←/→/↑/↓` | Move focus |
| `Super + Shift + ←/→/↑/↓` | Move window |
| `Super + Ctrl + ←/→/↑/↓` | Resize window |
| `Super + J` | Flip the split: side by side / stacked |
| `Super + B` | Next window opens below / beside this one |
| `Super + T` | Tabs on / off |
| `Super + S` / `Super + Shift + S` | Show or hide the scratchpad / send window to it |
| `Super + 1-9`, `Super + 0` | Switch to workspace 1–10 |
| `Super + Shift + 1-9`, `0` | Move window to workspace 1–10 |
| `Super + L` / `Super + M` | Lock / log out (asks first) |
| `Super + Shift + C` | Reload config (does **not** re-run `exec_always`) |
| `Super + Shift + R` | Restart i3 (re-runs `exec_always`) |

Screenshots go to `~/Pictures/Screenshots` and to the clipboard.

## CTF helpers

| Command | What it does |
|---|---|
| `target 10.10.11.5` | Shows the target in the bar until reboot (click to copy) |
| `nmap $(target)` | `target` alone prints it, so it works inside any command |
| `target copy` / `target clear` | Copy to the clipboard / forget it |

The VPN address appears in the bar while a `tun*`, `tap*` or `wg*` interface is up. Click it to copy your own IP (`LHOST`).

## Terminal: QTerminal

Shortcuts inside QTerminal (its own defaults, nothing to configure):

| Keybind | Action |
|---|---|
| `Ctrl + Shift + D` | Split below |
| `Ctrl + Shift + R` | Split right |
| `Ctrl + Shift + T` | New tab |
| `Alt + ←/→/↑/↓` | Move between panes |
| `Ctrl + Shift + M` | Toggle menu bar (hidden by default) |
| `Ctrl + D` | Close pane (the shell exits) |

**Why QTerminal and not Kitty.** Kitty draws with OpenGL, and without 3D the VM runs that on the CPU (llvmpipe). Measured on this VM with synthetic key presses and pixel diffing:

| Terminal | Resolution | Key-to-screen latency | CPU while output scrolls |
|---|---|---|---|
| Kitty, defaults | 1280x800 | 32 ms | ~207% (2 cores) |
| Kitty, one llvmpipe thread (first workaround) | 1920x1080 | 49 ms | ~115% |
| Kitty, tuned (`sync_to_monitor no`, `repaint_delay 3`, 2 llvmpipe threads) | 1920x1080 | 32 ms | ~140% |
| **QTerminal** | 1920x1080 | **16 ms** | ~100% |

The resolution matters: with software rendering the same Kitty went from 19 ms at 1280x800 to 32 ms at 1920x1080. The single-thread workaround looked good on CPU but doubled typing latency, so it was dropped.

QTerminal is also 10x slower at dumping 300k lines, but typing latency is what you feel. Kitty stays in the repo for a VM that gets virgl.

**Look.** QTerminal reads a konsole-format colour scheme. Two details cost time to find: `qtermwidget` does **not** search the user directory when a scheme is selected by *name*, so `qterminal-apply` stores the absolute path; and the file must follow the system format (every section has `Bold` / `Transparency`), otherwise the text renders invisible. The background is opaque, because see-through windows need a compositor.

## No compositor

The setup used `picom` for see-through windows. It was removed because it slowed down typing. Median key-to-screen time in QTerminal at 1920x1080 (50 key presses each):

| Setup | Latency |
|---|---|
| picom (`xrender`, `use-damage = false`), see-through terminal | 29 ms |
| picom, opaque terminal | 29 ms |
| **no picom, opaque terminal** | **16 ms** |

With damage tracking on, picom was fast too, but unfocused Qt windows lost their text. Rofi draws a solid menu when it runs on X11.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| Windows cover the bar | Polybar `override-redirect = true` makes it unmanaged, so i3 ignores its strut | Option removed from `polybar/config.ini` |
| Wallpaper has black edges after boot | `feh` ran at 1280x800, then the mode switch added unpainted area | The wallpaper is set again after `xrandr` in the i3 config |
| VM boots at 1280x800 | The virtual GPU's preferred mode | i3 forces 1920x1080; add `<resolution>` to the libvirt XML for the login screen too |
| Kitty does not start in the VM | `kitty.conf` pins `linux_display_server wayland` for the Hyprland host | Use QTerminal (default) or `kitty-vm` (forces X11) |
| QTerminal ignores the colour scheme / text invisible | Name lookup skips user dirs; scheme not in system format | `qterminal-apply` uses the absolute path and the generated scheme |
| Cannot tell which split is active | Default Qt palette draws loud white splitters | The `qt6ct` palette, set only for QTerminal in the i3 keybind |
| Autostart change has no effect | `i3-msg reload` skips `exec_always` | `Super + Shift + R` (restart) |
| `bat` / `fd` not found | Debian ships them as `batcat` / `fdfind` | Symlinks in `~/.local/bin` (install step 4) |
| Clipboard / auto-resize broken | `spice-vdagent` not running, or the display is not Spice | The i3 config starts it; use a Spice display in virt-manager |

---

## 🚧 Before you stow

These are personal configs shared for reference. Check these before using them as-is:

- **Hardware and names.** `hyprland.lua` hard-codes monitors (`HDMI-A-1` at 180 Hz, `eDP-1` at 144 Hz), Nvidia environment variables and a Turkish keyboard layout (`tr`).
- **Personal aliases.** `zsh/.zsh_aliases.zsh` has Docker/MSSQL helpers, `ssh es1/es2/es3` Elasticsearch shortcuts, a WireGuard `sudo` alias, and an `ai-up` (Ollama + Open WebUI) alias. Remove what you do not need.
- **Paths.** A few personal files contain `/home/xera` (`gtk-3.0` bookmarks). `apply-theme.sh` regenerates the generated ones; edit the bookmarks by hand. The Obsidian template writes to `~/Documents/Vault/.obsidian/snippets/`.
- **`install.sh`** installs a lot (Nvidia drivers, Docker, libvirt, Burp Suite, apps). Read it before running it.
- `stow` will not overwrite existing files. Move your old configs away first (`stow --adopt` pulls them into the repo, which you probably do not want).

## 🌄 Wallpapers

`wallpapers/` holds 76 images (about 170 MB) that the picker uses. **They are third-party artwork** (landscapes, game, anime and film fan art, car renders) collected from the web; their authors and licences were not recorded. **They are not covered by this repository's licence** and no rights in them are granted: they belong to their respective authors. Some screenshots in `assets/screenshots/` show one of them in the background.

If you are an author and want an image credited or removed, please open an issue. If you fork this repo, replace them with your own images or ones you have the right to redistribute. Details: [`THIRD_PARTY.md`](THIRD_PARTY.md).

## 🙏 Credits

This setup stands on other people's work. Files that come from them keep their original headers and licences; the full list, with licences, is in [`THIRD_PARTY.md`](THIRD_PARTY.md).

| Project | Used for | Licence |
|---|---|---|
| [HyDE Project](https://github.com/HyDE-Project/HyDE) (and [adi1090x/rofi](https://github.com/adi1090x/rofi)) | Origin of the Rofi launcher and applets under `rofi/` (since rewritten) | GPL-3.0 |
| [gh0stzk](https://github.com/gh0stzk/dotfiles) | `wallSelect.sh` wallpaper picker | GPL-3.0 |
| [JaKooLit](https://github.com/JaKooLit/Hyprland-Dots) | `cliphist.sh` | GPL-3.0 |
| [Catppuccin](https://github.com/catppuccin/kitty) | Kitty colour theme, palette values | MIT |
| [LazyVim](https://www.lazyvim.org) | Neovim starter in `nvim/` | Apache-2.0 |
| [omarchy](https://github.com/basecamp/omarchy) | Ideas only (system menu, cheatsheet, clamshell, caffeine), re-implemented from scratch | MIT |
| [Matugen](https://github.com/InioX/matugen), [SilentSDDM](https://github.com/uiriansan/SilentSDDM) | Colour generation, login theme (not bundled) | GPL-2.0, see upstream |

## 📄 License

Copyright (C) 2026 Eraybeylik. Licensed under the **GNU General Public License v3.0**: see [`LICENSE`](LICENSE). The repository includes GPL-3.0 code from other projects (see above), which is why the whole is GPL-3.0; MIT and Apache-2.0 parts keep their own licences ([`LICENSES/`](LICENSES/), `nvim/.config/nvim/LICENSE`). Wallpapers and images are **excluded**: see [Wallpapers](#-wallpapers).

These are personal configuration files, shared for reference, with **no warranty**. Read the scripts before you run them (`install.sh` uses `sudo` and downloads installers).
