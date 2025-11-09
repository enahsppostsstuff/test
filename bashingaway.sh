#!/bin/bash

# WorkstationOS Setup Script
# A minimal Debian-based development workstation
# Run as root or with sudo

set -e

echo "======================================"
echo "   WorkstationOS Installation"
echo "======================================"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root or with sudo"
    exit 1
fi

echo "[*] Updating package lists..."
apt update

echo "[*] Installing base dependencies..."
apt install -y build-essential git wget curl \
    xorg xinit libx11-dev libxft-dev libxinerama-dev \
    libfreetype6-dev fontconfig fonts-liberation

echo "[*] Installing NetworkManager for WiFi..."
apt install -y network-manager

echo "[*] Installing development tools..."
apt install -y neovim tmux python3 python3-pip

echo "[*] Installing ranger file manager..."
apt install -y ranger

echo "[*] Installing rofi launcher..."
apt install -y rofi

echo "[*] Creating build directory..."
mkdir -p /tmp/workstation-build
cd /tmp/workstation-build

echo "[*] Building dwm (window manager)..."
git clone https://git.suckless.org/dwm
cd dwm
make clean install
cd ..

echo "[*] Building st (terminal emulator)..."
git clone https://git.suckless.org/st
cd st
make clean install
cd ..

echo "[*] Creating user config directory..."
USER_HOME=$(eval echo ~${SUDO_USER})
mkdir -p "$USER_HOME/.config"
chown -R $SUDO_USER:$SUDO_USER "$USER_HOME/.config"

echo "[*] Setting up .xinitrc..."
cat > "$USER_HOME/.xinitrc" << 'EOF'
#!/bin/sh

# Start dwm
exec dwm
EOF
chmod +x "$USER_HOME/.xinitrc"
chown $SUDO_USER:$SUDO_USER "$USER_HOME/.xinitrc"

echo "[*] Creating basic tmux config..."
cat > "$USER_HOME/.tmux.conf" << 'EOF'
# Enable mouse support
set -g mouse on

# Set prefix to Ctrl-a
unbind C-b
set -g prefix C-a
bind C-a send-prefix

# Start windows at 1
set -g base-index 1
setw -g pane-base-index 1

# Easy config reload
bind r source-file ~/.tmux.conf \; display "Reloaded!"
EOF
chown $SUDO_USER:$SUDO_USER "$USER_HOME/.tmux.conf"

echo "[*] Cleaning up..."
cd /
rm -rf /tmp/workstation-build

echo ""
echo "======================================"
echo "   Installation Complete!"
echo "======================================"
echo ""
echo "WorkstationOS has been installed with:"
echo "  - dwm (window manager)"
echo "  - st (terminal emulator)"
echo "  - tmux (terminal multiplexer)"
echo "  - ranger (file manager)"
echo "  - rofi (app launcher)"
echo "  - neovim (text editor)"
echo "  - nmcli (WiFi tool)"
echo ""
echo "To start the system:"
echo "  1. Reboot or logout"
echo "  2. Login to your user"
echo "  3. Run: startx"
echo ""
echo "Basic usage:"
echo "  - Mod+Shift+Enter: Open terminal (st)"
echo "  - Mod+p: Launch rofi"
echo "  - Mod+Shift+c: Close window"
echo "  - Mod+Shift+q: Quit dwm"
echo ""
echo "Connect to WiFi:"
echo "  nmcli device wifi list"
echo "  nmcli device wifi connect SSID password PASSWORD"
echo ""