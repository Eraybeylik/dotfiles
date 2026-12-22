# Third-party notices

This repository is licensed under the **GNU General Public License v3.0** (see [`LICENSE`](LICENSE)). It is a personal dotfiles collection that builds on other people's work. This file records what is third-party, where it comes from, and under which terms, so that credit and licence obligations are visible.

If you are an author listed here (or one who should be) and something is wrong, missing or you want a file removed, please open an issue and it will be fixed.

## 1. Third-party works included, with a known source

| Files | Source | Licence | Notes |
|---|---|---|---|
| `hyprland/.config/hypr/scripts/wallSelect.sh` | [gh0stzk](https://github.com/gh0stzk/dotfiles) | GPL-3.0 (stated in the file header) | Adapted for this setup. The copyright header is kept. |
| `rofi/.config/rofi/scripts/cliphist.sh` | [JaKooLit/Hyprland-Dots](https://github.com/JaKooLit/Hyprland-Dots) | GPL-3.0 | The file header credits JaKooLit. |
| `rofi/.config/rofi/launchers/` , `rofi/.config/rofi/applets/` | The HyDE Project ([HyDE-Project/HyDE](https://github.com/HyDE-Project/HyDE), formerly [prasanthrangan/hyprdots](https://github.com/prasanthrangan/hyprdots)) | GPL-3.0 | The original files carried "Copyright: The HyDE Project". Their layouts follow [adi1090x/rofi](https://github.com/adi1090x/rofi) launcher styles, also GPL-3.0. The themes have since been rewritten around one base (`applets/menu.rasi`); the credit stays for the original layouts. |
| Animation curves in `quickshell/.config/quickshell/Theme.qml` | [caelestia-dots/shell](https://github.com/caelestia-dots/shell) | GPL-3.0 | Curve values and the popout idea; the panels themselves are written for this setup. |
| Look of `Wallpapers.qml` and `Menu.qml` in `quickshell/.config/quickshell/` | [ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum) | AGPL-3.0 | Ideas only (slanted previews, colour filter, page tabs, gliding selection); no code was copied. |
| Idea of `quickshell/.config/quickshell/WorkspaceMap.qml` | [Shanu-Kumawat/quickshell-overview](https://github.com/Shanu-Kumawat/quickshell-overview), [diegoMalagrida/pocket-dots](https://github.com/diegoMalagrida/pocket-dots) | MIT, GPL-3.0 | Idea only (workspaces as small screens, dragging windows); no code was copied. |
| `kitty/.config/kitty/theme.conf` | [Catppuccin for Kitty](https://github.com/catppuccin/kitty), by Pocco81 | MIT, (c) 2021 Catppuccin | Licence text: [`LICENSES/Catppuccin-MIT.txt`](LICENSES/Catppuccin-MIT.txt). |
| Catppuccin Mocha palette values in `starship/.config/starship.toml` | [Catppuccin](https://github.com/catppuccin) | MIT | Colour names/values only. Most of them are overridden by Matugen colours at runtime. |
| `nvim/.config/nvim/` | [LazyVim starter](https://github.com/LazyVim/starter) | Apache-2.0 | The original `LICENSE` is kept in that directory. |

## 2. Included, source not recorded

These came from the owner's earlier setup and the original authors were not written down. They are listed so they can be attributed (or removed) once the source is confirmed.

- `wlogout/.config/wlogout/layout` and `wlogout/.config/wlogout/icons/`
- `fastfetch/.config/fastfetch/images/sakurafetch.png`
- `hyprland/.config/hypr/scripts/`: `wlogout.sh` (the monitor-scaling logic matches common community wlogout launchers), `apply-wallpaper.sh`

## 3. Wallpapers and images

`wallpapers/` contains 76 images that are **third-party artwork** (landscapes, game, anime and film fan art, car renders) collected from the web. The authors and licences of the individual images were not recorded. **No rights in them are granted by this repository**, and the GPL-3.0 above does not apply to them. They belong to their respective authors.

Some screenshots under `assets/screenshots/` show one of these wallpapers behind the windows. The screenshots are provided to illustrate the configuration.

## 4. Not bundled

These are installed separately by `install.sh` / the Kali instructions and keep their own licences. Nothing from them is redistributed here: Hyprland, Waybar, Rofi, Kitty, QTerminal, i3, Polybar, swaync, wlogout, hyprlock, [Matugen](https://github.com/InioX/matugen) (GPL-2.0), [SilentSDDM](https://github.com/uiriansan/SilentSDDM), the icon and cursor themes (Papirus, Capitaine) and the fonts. Fonts are fetched from their official releases; [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts/blob/HEAD/LICENSE) documents the licence of each patched font.

## 5. Original work

To the best of the owner's knowledge, these were written for this repository and are copyright (C) 2026 Eraybeylik, licensed under GPL-3.0: the Hyprland Lua configuration (`hyprland.lua`, `keybinds.lua`, `programs.lua`), the Waybar theme, `apply-theme.sh`, `screen-filter.sh`, `caffeine.sh`, `lid.sh`, `power-auto.sh`, `sysmenu.sh`, `keybinds-cheatsheet.sh`, the palette and Matugen wiring, the i3 / Polybar / QTerminal setup for Kali, `install.sh` and the documentation. Anything not listed in sections 1 and 2 is believed to be original; if you recognise it from elsewhere, please say so.

Several ideas were ported from [omarchy](https://github.com/basecamp/omarchy) (MIT) and re-implemented from scratch; no code was copied.
