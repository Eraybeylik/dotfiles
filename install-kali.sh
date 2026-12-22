#!/usr/bin/env bash
# Kali + i3 (VM) setup: packages, font, dotfiles, terminal look.
# Run as your normal user from ~/.dotfiles; safe to run again.
set -Eeuo pipefail

info() { printf '\033[0;34m==>\033[0m %s\n' "$1"; }
trap 'echo "Stopped at line $LINENO. Fix the error above and run the script again." >&2' ERR

[ "$EUID" -ne 0 ] || { echo "Run as your normal user, not root." >&2; exit 1; }
command -v apt-get >/dev/null || { echo "This script is for Kali / Debian. On Arch use install.sh." >&2; exit 1; }
cd "$(dirname "$(readlink -f "$0")")"

STOW_PKGS=(dunst flameshot i3 polybar qterminal rofi starship zsh)
APT_PKGS=(
    kali-desktop-i3 polybar rofi feh dunst qterminal qt6ct thunar firefox-esr
    flameshot xfce4-clipman i3lock-color xclip xdotool imagemagick libnotify-bin
    spice-vdagent network-manager-applet pavucontrol pulseaudio-utils
    git stow curl xz-utils zsh starship eza bat fzf zoxide atuin direnv fd-find ripgrep
)

info "Installing packages"
sudo apt-get update
sudo apt-get install -y "${APT_PKGS[@]}"

font_dir="$HOME/.local/share/fonts/GeistMono"
if [ ! -d "$font_dir" ]; then
    info "Installing GeistMono Nerd Font"
    tmp=$(mktemp -d)
    curl -fL -o "$tmp/font.tar.xz" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/GeistMono.tar.xz
    mkdir -p "$font_dir"
    tar -xf "$tmp/font.tar.xz" -C "$font_dir"
    rm -r "$tmp"
    fc-cache -f
fi

info "Linking dotfiles"
mkdir -p "$HOME/.config" "$HOME/.local/bin" "$HOME/.local/share"
backup="$HOME/.dotfiles-backup/$(date +%F_%H-%M-%S)"
# Move real files that are in the way; links that already point here stay
for pkg in "${STOW_PKGS[@]}"; do
    while IFS= read -r file; do
        target="$HOME/${file#"$pkg"/}"
        if [ -e "$target" ] && [ "$(readlink -f "$target")" != "$PWD/$file" ]; then
            mkdir -p "$backup/$(dirname "${file#"$pkg"/}")"
            mv "$target" "$backup/${file#"$pkg"/}"
            echo "    moved $target to $backup"
        fi
    done < <(find "$pkg" -type f)
    stow --target="$HOME" "$pkg"
done

# Debian names these differently from what the configs expect
ln -sf /usr/bin/batcat "$HOME/.local/bin/bat"
ln -sf /usr/bin/fdfind "$HOME/.local/bin/fd"

info "Applying the terminal look"
"$HOME/.local/bin/qterminal-apply" || echo "    Close all terminals and log in again: i3 applies it at login."

if ! compgen -G "$HOME/Pictures/wallpaper.*" >/dev/null; then
    wall=$(find /usr/share/backgrounds/kali-16x9 -name '*.jpg' -o -name '*.png' 2>/dev/null | sort | head -1)
    mkdir -p "$HOME/Pictures"
    [ -z "$wall" ] || ln -s "$wall" "$HOME/Pictures/wallpaper.${wall##*.}"
fi

[ "$(getent passwd "$USER" | cut -d: -f7)" = "$(command -v zsh)" ] || chsh -s "$(command -v zsh)"

info "Done. Log out and choose \"i3\" at the login screen. Super+K lists every key."
