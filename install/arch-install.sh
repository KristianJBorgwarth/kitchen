#!/bin/bash
PKGFILE="packages.txt"
SOURCE_DIR="$HOME/source"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$SOURCE_DIR"

sudo pacman -Sy

while IFS= read -r pkg; do
  [ -z "$pkg" ] && continue 
  case "$pkg" in \#*) continue ;; esac
  echo "==> Installing $pkg"
  sudo pacman -S --needed --noconfirm "$pkg"
done < "$PKGFILE"

sudo pacman -S --needed --noconfirm base-devel
sudo pacman -S --needed --noconfirm openssh
sudo pacman -S --needed --noconfirm network-manager-applet libnotify
sudo pacman -S --needed --noconfirm papirus-icon-theme nwg-look qt5ct qt6ct
sudo pacman -S --needed --noconfirm xorg-xwayland

# quickshell (not in packages.txt: ubuntu has no package, see ubuntu-install.sh)
sudo pacman -S --needed --noconfirm quickshell
# qsb, to rebuild quickshell/shaders/*.qsb after editing a shader (the built ones are in git)
sudo pacman -S --needed --noconfirm qt6-shadertools

# hyprland (ubuntu gets it from a PPA, see hyprland-debs.sh); a system update keeps it current
sudo pacman -S --needed --noconfirm hyprland xdg-desktop-portal-hyprland

# infra tools (not in packages.txt: no ubuntu package under this name)
sudo pacman -S --needed --noconfirm hcloud libfido2 sops opentofu fluxcd

# media tools
sudo pacman -S --needed --noconfirm picard
sudo pacman -S --needed --noconfirm feishin

if [ -d "$SOURCE_DIR/yay" ]; then
    git -C "$SOURCE_DIR/yay" pull
else
    git clone https://aur.archlinux.org/yay.git "$SOURCE_DIR/yay"
fi
(cd "$SOURCE_DIR/yay" && makepkg -si --noconfirm)

yay -Sy
yay -S --needed --noconfirm proton-mail-bin
yay -S --needed --noconfirm brave-bin

# display manager
sudo pacman -S --needed --noconfirm sddm
yay -S --needed --noconfirm sddm-silent-theme
sudo ln -sf "$REPO_DIR/sddm/sddm.conf" /etc/sddm.conf
sudo systemctl enable sddm
