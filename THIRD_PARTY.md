# Third-party notices

This repository is licensed under the **GNU General Public License v3.0** (see [`LICENSE`](LICENSE)). It is a personal dotfiles collection that builds on other people's work. This file records what is third-party, where it comes from, and under which terms, so that credit and licence obligations are visible.

If you are an author listed here (or one who should be) and something is wrong, missing or you want a file removed, please open an issue and it will be fixed.

## 1. Third-party works included, with a known source

| Files | Source | Licence | Notes |
|---|---|---|---|
| `rofi/.config/rofi/launchers/` , `rofi/.config/rofi/applets/` | The HyDE Project ([HyDE-Project/HyDE](https://github.com/HyDE-Project/HyDE), formerly [prasanthrangan/hyprdots](https://github.com/prasanthrangan/hyprdots)) | GPL-3.0 | The original files carried "Copyright: The HyDE Project". Their layouts follow [adi1090x/rofi](https://github.com/adi1090x/rofi) launcher styles, also GPL-3.0. The themes have since been rewritten around one base (`applets/menu.rasi`); the credit stays for the original layouts. |
| Animation curves and times in `quickshell/.config/quickshell/Theme.qml` | [caelestia-dots/shell](https://github.com/caelestia-dots/shell) | GPL-3.0 | Curve values and animation times are taken from it. Ideas only: the frame around the screen, panels growing out of it, the tabbed panel, toasts. The components themselves are written for this setup. |
| Look of `Wallpapers.qml` and `Menu.qml` in `quickshell/.config/quickshell/` | [ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum) | AGPL-3.0 | Ideas only (slanted previews, colour filter, page tabs, gliding selection); no code was copied. |
| Idea of `quickshell/.config/quickshell/WorkspaceMap.qml` | [Shanu-Kumawat/quickshell-overview](https://github.com/Shanu-Kumawat/quickshell-overview), [diegoMalagrida/pocket-dots](https://github.com/diegoMalagrida/pocket-dots) | MIT, GPL-3.0 | Idea only (workspaces as small screens, dragging windows); no code was copied. |
| `kitty/.config/kitty/theme.conf` | [Catppuccin for Kitty](https://github.com/catppuccin/kitty), by Pocco81 | MIT, (c) 2021 Catppuccin | Licence text: [`LICENSES/Catppuccin-MIT.txt`](LICENSES/Catppuccin-MIT.txt). |
| Colour values of the themes in `matugen/.config/matugen/themes.json` | [Catppuccin](https://github.com/catppuccin/catppuccin), [gruvbox](https://github.com/morhetz/gruvbox), [nightfox.nvim](https://github.com/EdenEast/nightfox.nvim), [Nord](https://github.com/nordtheme/nord), [tokyonight.nvim](https://github.com/folke/tokyonight.nvim) | MIT; tokyonight.nvim: Apache-2.0 | Colour values only; in-between shades are mixed from them. "Midnight" and "Black & White" are this repository's own. |
| Catppuccin Mocha palette values in `starship/.config/starship.toml` | [Catppuccin](https://github.com/catppuccin) | MIT | Colour names/values only. Most of them are overridden by Matugen colours at runtime. |
| `nvim/.config/nvim/` | [LazyVim starter](https://github.com/LazyVim/starter) | Apache-2.0 | The original `LICENSE` is kept in that directory. |

## 2. Included, source not recorded

These came from the owner's earlier setup and the original authors were not written down. They are listed so they can be attributed (or removed) once the source is confirmed.

- `fastfetch/.config/fastfetch/images/sakurafetch.png`
- `hyprland/.config/hypr/scripts/apply-wallpaper.sh`

## 3. Wallpapers and images

`wallpapers/` contains 46 images that are **third-party artwork** (landscapes, game, film, Linux themed and black-and-white) collected from the web and from other dotfiles repositories. Unless the table says otherwise, the licences of the artworks were not stated; a licence on a collection does not cover the artists' works in it. The images from the collections were scaled down to 2560 pixels and saved again. **No rights in them are granted by this repository**, and the GPL-3.0 above does not apply to them. They belong to their respective authors.

| File | Found at |
|---|---|
| `rivendell-night.jpg` | [wallhaven.cc/w/4od2dp](https://wallhaven.cc/w/4od2dp) |
| `hobbit-hole-night.jpg` | [wallhaven.cc/w/8gkg3k](https://wallhaven.cc/w/8gkg3k), which names [keremyurtseven3 on ArtStation](https://www.artstation.com/keremyurtseven3) |
| `rivendell-bridge.jpg` | [wallhaven.cc/w/mpg83k](https://wallhaven.cc/w/mpg83k) |
| `archway-silhouette.jpg` | [wallhaven.cc/w/45j6k5](https://wallhaven.cc/w/45j6k5) |
| `motherboard.jpg` | [wallhaven.cc/w/42kgdg](https://wallhaven.cc/w/42kgdg) |
| `arch-terminal.png` | [wallhaven.cc/w/jexovp](https://wallhaven.cc/w/jexovp) |
| `penguin-hacker.png` | [wallhaven.cc/w/43j8e6](https://wallhaven.cc/w/43j8e6) |
| `rivendell-golden.jpg` | [wallhaven.cc/w/28pzvg](https://wallhaven.cc/w/28pzvg) |
| `floating-island.jpg` | "Island in the sky" by Surendra Rajawat, from [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/surendra_rajawat-island_in_the_sky.jpg) |
| `black-hole.jpg` | [caelestia-dots/shell](https://github.com/caelestia-dots/shell/blob/HEAD/assets/wallpaper.webp), artist not recorded |
| `aurora-camp.jpg` | [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/alena_aenami-aurora_camping.jpg), credited to Alena Aenami |
| `castle-sunset.jpg` | [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/alena_aenami-castle_in_the_sky.jpg), credited to Alena Aenami |
| `witcher-sunset.jpg` | [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/alena_aenami-the_witcher.jpg), credited to Alena Aenami |
| `autumn-valley.jpg` | [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/andrey_maximov-skyforge_autumn.jpg), credited to Andrey Maximov |
| `rice-terraces.jpg` | [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/ferdinand_ladera-rice_terraces.jpg), credited to Ferdinand Ladera |
| `ancient-tree.jpg` | [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/gustavo_arteaga-ancient_tree_shrine.png), credited to Gustavo Arteaga |
| `giants-causeway.jpg` | [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/gustavo_arteaga-monolith_on_giants_causeway.jpg), credited to Gustavo Arteaga |
| `misty-mountains.jpg` | [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/kvacm-misty_mountains.jpg), credited to kvacm |
| `spring-mountain.jpg` | [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/matt_carlson-spring_mountain.png), credited to Matt Carlson |
| `red-canyon.jpg` | [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/quentinmarsollier-unexplored.png), credited to Quentin Marsollier |
| `moonlit-castle.jpg` | [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/rmradev-vampire_castle.jpg), credited to rmradev |
| `meadow-castle.jpg` | [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/sylvain_sarrailh-ghosts_of_the_meadow.jpg), credited to Sylvain Sarrailh |
| `wolf-redwoods.jpg` | [DenverCoder1/minimalistic-wallpaper-collection](https://github.com/DenverCoder1/minimalistic-wallpaper-collection/blob/HEAD/images/tyler_smith-redwoods_wolf.jpg), credited to Tyler Smith |
| `waterfall-city.jpg` | [Ajaymanikandan0x/hyprland_wallpapers](https://github.com/Ajaymanikandan0x/hyprland_wallpapers/blob/HEAD/City_Architecture/waterfall%20city.jpg), artist not recorded |
| `fox-cottage.jpg` | [Ajaymanikandan0x/hyprland_wallpapers](https://github.com/Ajaymanikandan0x/hyprland_wallpapers/blob/HEAD/Animals/cute-fox-near-a-cottage.jpg), artist not recorded |
| `linux-is-coming.png` | [linuxdotexe/nordic-wallpapers](https://github.com/linuxdotexe/nordic-wallpapers/blob/HEAD/wallpapers/linux-is-coming-4k.png), artist not recorded |
| `snow-valley.jpg` | [JaKooLit/Wallpaper-Bank](https://github.com/JaKooLit/Wallpaper-Bank/blob/HEAD/wallpapers/Fantasy-Snow-Valley.png), artist not recorded |
| `planets.jpg` | [D3Ext/aesthetic-wallpapers](https://github.com/D3Ext/aesthetic-wallpapers/blob/HEAD/images/colorful-planets.jpg), artist not recorded |
| `understand.png` | [Wallhaven](https://wallhaven.cc/w/6ox1ql), artist not recorded; converted to gray |
| `moon-penguin.png` | [Wallhaven](https://wallhaven.cc/w/763ryv), artist not recorded; converted to gray |
| `desert-peak.jpg` | [Wallhaven](https://wallhaven.cc/w/5golj1), artist not recorded; converted to gray |
| `moonrise-tree.jpg` | [Wallhaven](https://wallhaven.cc/w/495xd1), artist not recorded; converted to gray |
| `star-swirl.jpg` | [Wallhaven](https://wallhaven.cc/w/gpj7mq), artist not recorded; converted to gray |
| `contour-lines.jpg` | [Wallhaven](https://wallhaven.cc/w/x6m913), artist not recorded; converted to gray |
| `wireframe-horizon.jpg` | [Wallhaven](https://wallhaven.cc/w/ml3jm8), artist not recorded; converted to gray |
| `dotted-planet.png` | [Wallhaven](https://wallhaven.cc/w/mlr3x1), artist not recorded; converted to gray |
| `rocket-launch.png` | [Wallhaven](https://wallhaven.cc/w/yjkd1k), artist not recorded; converted to gray |
| `light-ring.png` | [Wallhaven](https://wallhaven.cc/w/l3peqp), artist not recorded; converted to gray |
| `arch-mono.png` | [Wallhaven](https://wallhaven.cc/w/zp92gy), artist not recorded; converted to gray |
| `focus-statue.jpg` | [Wallhaven](https://wallhaven.cc/w/1qqv39), artist not recorded; converted to gray |
| `space-whale.png` | [Wallhaven](https://wallhaven.cc/w/rqqy5m), artist not recorded; converted to gray |
| `circuit-board.jpg` | [Wallhaven](https://wallhaven.cc/w/01j93v), artist not recorded; converted to gray |
| `keep-it-simple.png` | [formicasoftware/Minimalist-productivity-wallpapers](https://github.com/formicasoftware/Minimalist-productivity-wallpapers), CC0-1.0; background darkened to black |
| `1320630.jpeg`, `linus.jpeg`, `lotr.jpg` | not recorded |

Some screenshots under `assets/screenshots/` show one of these wallpapers behind the windows. The screenshots are provided to illustrate the configuration.

## 4. Not bundled

These are installed separately by `install.sh` / the Kali instructions and keep their own licences. Nothing from them is redistributed here: Hyprland, Quickshell, Rofi, Kitty, QTerminal, i3, Polybar, dunst, hyprlock, [Matugen](https://github.com/InioX/matugen) (GPL-2.0), the icon and cursor themes (Papirus, Capitaine) and the fonts. Fonts are fetched from their official releases; [Nerd Fonts](https://github.com/ryanoasis/nerd-fonts/blob/HEAD/LICENSE) documents the licence of each patched font.

## 5. Original work

To the best of the owner's knowledge, these were written for this repository and are copyright (C) 2026 Eraybeylik, licensed under GPL-3.0: the Hyprland Lua configuration (`hyprland.lua`, `keybinds.lua`, `programs.lua`), the Quickshell shell including the penguin sprites (apart from the parts named in section 1), the login theme, `apply-theme.sh`, `screen-filter.sh`, `caffeine.sh`, `lid.sh`, `power-auto.sh`, `performance.sh`, `lock.sh`, the palette and Matugen wiring, the i3 / Polybar / QTerminal setup for Kali, `install.sh` and the documentation. Anything not listed in sections 1 and 2 is believed to be original; if you recognise it from elsewhere, please say so.

Several ideas were ported from [omarchy](https://github.com/basecamp/omarchy) (MIT) and re-implemented from scratch; no code was copied.
