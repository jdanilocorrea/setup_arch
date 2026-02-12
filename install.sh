#!/usr/bin/env bash

# Cores para o output
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${GREEN}### Iniciando o Provisionamento DevOps - Arch Linux ###${NC}"

# 1. Ajuste de DNS e Internet
echo "Configurando DNS estável..."
echo -e "nameserver 1.1.1.1\nnameserver 8.8.8.8" | sudo tee /etc/resolv.conf

# 2. Instalação do Yay (AUR Helper)
if ! command -v yay &> /dev/null; then
    echo "Instalando Yay..."
    sudo pacman -S --needed base-devel git
    git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
    cd /tmp/yay-bin && makepkg -si --noconfirm
fi

# 3. Adicionar Repositório Chaotic-AUR (Para Brave, Docker Desktop, etc)
echo "Configurando Chaotic-AUR..."
sudo pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com
sudo pacman-key --lsign-key 3056513887B78AEB
sudo pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst'
sudo pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst'
echo -e "\n[chaotic-aur]\nInclude = /etc/pacman.d/chaotic-mirrorlist" | sudo tee -a /etc/pacman.conf
sudo pacman -Sy

# 4. Instalação de Pacotes (A sua Stack)
echo "Instalando Pacotes..."
PACKAGES=(
    neovim hyprland waybar brave-browser docker docker-compose 
    python-pip python-virtualenv nodejs npm ripgrep fd
    ttf-jetbrains-mono-nerd ttf-font-awesome code
)
sudo pacman -S --noconfirm "${PACKAGES[@]}"

# 5. Configuração do Docker
echo "Configurando Docker..."
sudo systemctl enable --now docker
sudo usermod -aG docker $USER

# 6. Parâmetro de Boot (USB Fix)
echo "Configurando USB Autosuspend fix..."
# Nota: Como o nome do arquivo .conf do systemd-boot muda, buscamos o atual
ENTRY_FILE=$(ls /boot/loader/entries/*.conf | head -n 1)
if ! grep -q "usbcore.autosuspend=-1" "$ENTRY_FILE"; then
    sudo sed -i 's/options /options usbcore.autosuspend=-1 /' "$ENTRY_FILE"
fi

echo -e "${GREEN}### Setup Finalizado! Reinicie o sistema. ###${NC}"