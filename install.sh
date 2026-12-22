#!/usr/bin/env bash

# ============================================================
#  xera's full Arch install script
#  Fresh install -> packages + services + dotfiles + GTK fixes
# ============================================================

set -Eeuo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
error()   { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }
step()    { echo -e "\n${CYAN}==>${NC} $1"; }

trap 'error "Script stopped unexpectedly. Last command failed."' ERR

[ "${EUID}" -eq 0 ] && error "Do not run this script as root!"

DOTFILES_DIR="${HOME}/.dotfiles"
ZPROFILE="${HOME}/.zprofile"

# ------------------------------------------------------------
# Package lists
# ------------------------------------------------------------
PACMAN_PKGS=(
  amd-ucode
  adw-gtk-theme
  atuin
  awww
  base
  base-devel
  bat
  bc
  blueman
  bluez
  bluez-utils
  capitaine-cursors
  brightnessctl
  btop
  cliphist
  curl
  ddcutil
  direnv
  dnsmasq
  docker
  docker-buildx
  docker-compose
  dosfstools
  efibootmgr
  egl-wayland
  eza
  fastfetch
  fd
  fuse3
  fzf
  git-delta
  git
  grub
  gst-plugin-pipewire
  gtk3
  gtk4
  gvfs
  hypridle
  hyprland
  hyprlock
  hyprpicker
  imagemagick
  jq
  kitty
  lazydocker
  lazygit
  less
  libnotify
  libpulse
  libva-nvidia-driver
  libvirt
  linux
  linux-firmware
  linux-headers
  mtools
  nano
  neovim
  network-manager-applet
  networkmanager
  nodejs
  noto-fonts
  noto-fonts-emoji
  npm
  nvidia-open-dkms
  nvidia-utils
  nwg-look
  os-prober
  otf-geist-mono-nerd
  pacman-contrib
  papirus-icon-theme
  pavucontrol
  pciutils
  pipewire
  pipewire-alsa
  pipewire-jack
  pipewire-pulse
  playerctl
  polkit-kde-agent
  power-profiles-daemon
  python-pyquery
  psmisc
  python-requests
  qalculate-gtk
  qemu-audio-spice
  qemu-base
  qemu-chardev-spice
  qemu-full
  qemu-hw-display-qxl
  qemu-ui-spice-app
  qemu-ui-spice-core
  qt5-wayland
  qt5ct
  qt6-imageformats
  qt6-svg
  qt6-wayland
  qt6ct
  quickshell
  ripgrep
  rofi
  sddm
  sof-firmware
  sound-theme-freedesktop
  speedtest-cli
  spice-vdagent
  starship
  stow
  sudo
  tesseract
  tesseract-data-eng
  tesseract-data-tur
  swappy
  thunar
  thunar-archive-plugin
  file-roller
  tumbler
  udiskie
  ttf-fira-code
  ttf-fira-sans
  ttf-iosevka-nerd
  ttf-jetbrains-mono-nerd
  ttf-nerd-fonts-symbols
  unzip
  virt-manager
  wget
  wireguard-tools
  wireplumber
  wl-clipboard
  wpa_supplicant
  xdg-desktop-portal-hyprland
  xdg-user-dirs
  xdg-utils
  zoxide
  yazi
  zram-generator
  zsh

  # GTK / GSettings / icon / mime fix packages
  adwaita-icon-theme
  gdk-pixbuf2
  glib2
  gsettings-desktop-schemas
  hicolor-icon-theme
  librsvg
  shared-mime-info
  xdg-desktop-portal-gtk
)

AUR_PKGS=(
  bridge-utils
  burpsuite
  cloudflare-warp-bin
  matugen
  google-chrome
  grimblast-git
  obsidian
  pycharm
  sddm-silent-theme
  sublime-text-4
  vesktop-bin
  visual-studio-code-bin
  waypaper
)

# ------------------------------------------------------------
step "1. System update"
# ------------------------------------------------------------
info "Updating system..."
sudo pacman -Syu --noconfirm
success "System updated"

# ------------------------------------------------------------
step "2. yay installation"
# ------------------------------------------------------------
if ! command -v yay >/dev/null 2>&1; then
  info "Installing yay..."
  sudo pacman -S --noconfirm --needed git base-devel
  rm -rf /tmp/yay
  git clone https://aur.archlinux.org/yay.git /tmp/yay
  (
    cd /tmp/yay
    makepkg -si --noconfirm
  )
  success "yay installed"
else
  success "yay already installed"
fi

# ------------------------------------------------------------
step "3. Pacman packages"
# ------------------------------------------------------------
info "Installing pacman packages..."
sudo pacman -S --noconfirm --needed "${PACMAN_PKGS[@]}"
success "Pacman packages installed"

# ------------------------------------------------------------
step "4. AUR packages"
# ------------------------------------------------------------
info "Installing AUR packages..."
yay -S --noconfirm --needed "${AUR_PKGS[@]}"
success "AUR packages installed"

# ------------------------------------------------------------
step "5. uv (Python package manager)"
# ------------------------------------------------------------
if ! command -v uv >/dev/null 2>&1 && [ ! -x "${HOME}/.local/bin/uv" ]; then
  info "Installing uv..."
  curl -LsSf https://astral.sh/uv/install.sh | sh
  success "uv installed"
else
  success "uv already installed"
fi

# ------------------------------------------------------------
step "6. opencode CLI"
# ------------------------------------------------------------
if ! command -v opencode >/dev/null 2>&1 && [ ! -x "${HOME}/.opencode/bin/opencode" ]; then
  info "Installing opencode..."
  curl -fsSL https://opencode.ai/install | bash
  success "opencode installed"
else
  success "opencode already installed"
fi

# Make uv/opencode visible to the rest of this script run (matches ~/.zshrc PATH)
export PATH="${HOME}/.local/bin:${HOME}/.opencode/bin:${PATH}"

# ------------------------------------------------------------
step "7. Services"
# ------------------------------------------------------------
info "Enabling NetworkManager..."
sudo systemctl enable --now NetworkManager

info "Enabling Bluetooth..."
sudo systemctl enable --now bluetooth

info "Loading i2c-dev for external monitor brightness (ddcutil)..."
echo i2c-dev | sudo tee /etc/modules-load.d/i2c-dev.conf >/dev/null

info "Enabling power-profiles-daemon..."
sudo systemctl enable --now power-profiles-daemon

info "Enabling Docker..."
sudo systemctl enable --now docker

info "Enabling libvirt (virt-manager)..."
sudo systemctl enable --now libvirtd.socket

info "Enabling SDDM..."
sudo systemctl enable sddm

info "Enabling PipeWire user services..."
systemctl --user enable --now pipewire pipewire-pulse wireplumber || true

# awww-daemon is launched via Hyprland autostart (exec-once = awww-daemon)
success "Services configured"

# ------------------------------------------------------------
step "8. User group memberships"
# ------------------------------------------------------------
info "Adding user to required groups..."
sudo usermod -aG libvirt,docker "${USER}" || true
success "Group memberships set (re-login required)"

# ------------------------------------------------------------
step "9. GTK / schema / mime / pixbuf fixes"
# ------------------------------------------------------------
info "Updating schemas and caches..."
sudo glib-compile-schemas /usr/share/glib-2.0/schemas || true
sudo update-mime-database /usr/share/mime || true
sudo gdk-pixbuf-query-loaders --update-cache || true
success "GTK caches updated"

# ------------------------------------------------------------
step "10. XDG_DATA_DIRS fix"
# ------------------------------------------------------------
if [ -f "${ZPROFILE}" ]; then
  cp "${ZPROFILE}" "${ZPROFILE}.bak.$(date +%s)"
fi

if grep -q '^export XDG_DATA_DIRS=' "${ZPROFILE}" 2>/dev/null; then
  sed -i 's|^export XDG_DATA_DIRS=.*$|export XDG_DATA_DIRS="/usr/local/share:/usr/share"|' "${ZPROFILE}"
else
  {
    echo ""
    echo "# GTK / GSettings fix"
    echo 'export XDG_DATA_DIRS="/usr/local/share:/usr/share"'
  } >> "${ZPROFILE}"
fi
success "~/.zprofile updated"

# ------------------------------------------------------------
step "11. XDG user directories"
# ------------------------------------------------------------
xdg-user-dirs-update || true
success "XDG directories created"

# ------------------------------------------------------------
step "12. Dotfiles"
# ------------------------------------------------------------
if [ ! -d "${DOTFILES_DIR}" ]; then
  info "Cloning dotfiles..."
  # GitHub always exits 1 here, so check the greeting instead of the exit code
  if { ssh -o BatchMode=yes -T git@github.com 2>&1 || true; } | grep -q "successfully authenticated"; then
    git clone git@github.com:Eraybeylik/dotfiles.git "${DOTFILES_DIR}"
  else
    warn "No SSH key found, cloning via HTTPS..."
    git clone https://github.com/Eraybeylik/dotfiles.git "${DOTFILES_DIR}"
  fi
else
  info "Dotfiles already present, pulling latest..."
  (
    cd "${DOTFILES_DIR}"
    git pull --ff-only || true
  )
fi

if [ -d "${DOTFILES_DIR}" ]; then
  cd "${DOTFILES_DIR}"
  info "Linking dotfiles with stow..."
  for pkg in btop fastfetch gtk-3.0 gtk-4.0 hyprland kitty matugen nvim qtct quickshell rofi starship wallpapers zsh; do
    stow "${pkg}" || warn "Could not link '${pkg}' (existing files in the way?), skipping"
  done
  success "Dotfiles linked"

  # Copied (not symlinked) and root-owned: it runs via passwordless sudo, so a
  # user-writable target would be a root escalation path.
  info "Installing reboot-to-windows (power menu) + sudoers rule..."
  sudo install -m 755 -o root -g root system/reboot-to-windows /usr/local/bin/reboot-to-windows
  sudoers_tmp="$(mktemp)"
  printf '%s ALL=(root) NOPASSWD: /usr/local/bin/reboot-to-windows\n' "${USER}" >"${sudoers_tmp}"
  if sudo visudo -cf "${sudoers_tmp}" >/dev/null; then
    sudo install -m 440 -o root -g root "${sudoers_tmp}" /etc/sudoers.d/reboot-to-windows
    success "reboot-to-windows installed"
  else
    warn "sudoers rule failed validation, skipping"
  fi
  rm -f "${sudoers_tmp}"

  info "Configuring SilentSDDM login theme (matugen-synced)..."
  sudo system/sddm/setup-sddm-theme.sh && success "SDDM theme configured" || warn "SDDM theme setup failed, keeping default greeter"

  info "Rendering the color palette..."
  "${HOME}/.config/hypr/scripts/apply-theme.sh" || warn "Run ~/.config/hypr/scripts/apply-theme.sh after logging in to Hyprland"
else
  warn "Dotfiles directory not found, skipping stow"
fi

# ------------------------------------------------------------
step "13. Wallpaper directory"
# ------------------------------------------------------------
mkdir -p "${HOME}/Pictures/Wallpapers"
success "Wallpaper directory ready"

# ------------------------------------------------------------
step "14. Default shell"
# ------------------------------------------------------------
if [ "${SHELL}" != "$(command -v zsh)" ]; then
  info "Setting default shell to zsh..."
  chsh -s "$(command -v zsh)"
  success "Zsh set as default shell (re-login required)"
else
  success "Zsh already default"
fi

# ------------------------------------------------------------
step "15. Final checks"
# ------------------------------------------------------------
for cmd in qs rofi hyprlock qalc fuser pavucontrol blueman-manager nmtui brightnessctl playerctl docker virt-manager Hyprland matugen fastfetch waypaper fzf eza atuin direnv yazi delta swappy subl opencode uv lazygit lazydocker checkupdates; do
  if command -v "${cmd}" >/dev/null 2>&1; then
    success "${cmd} found"
  else
    warn "${cmd} not found"
  fi
done

echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  Installation complete!${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "  1. Reboot the system"
echo "  2. Select Hyprland on the login screen"
echo "  3. Group memberships (docker, libvirt) activate after re-login"
echo "  4. awww-daemon starts automatically via Hyprland autostart"
echo ""
echo -e "${CYAN}Notes:${NC}"
echo "  - If GTK / GSettings breaks, check XDG_DATA_DIRS in ~/.zprofile"
echo "  - Docker may require re-login to use without sudo"
echo "  - Re-login before using virt-manager with libvirt"
