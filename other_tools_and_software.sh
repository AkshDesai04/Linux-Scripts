#!/bin/bash
# Installs miscellaneous tools: remote desktop, creative software,
# network diagnostics, and file transfer utilities.

set +e

echo "=== Installing Other Tools and Software ==="

# --- Remote Desktop ---

echo "--- Installing Remmina ---"
sudo apt-get install -y remmina

echo "--- Ensuring SSH client is installed ---"
sudo apt-get install -y openssh-client

echo "--- Installing AnyDesk ---"
wget -qO - https://keys.anydesk.com/repos/DEB-GPG-KEY | sudo apt-key add -
echo "deb http://deb.anydesk.com/ all main" | sudo tee /etc/apt/sources.list.d/anydesk-stable.list
sudo apt-get update
sudo apt-get install -y anydesk

# --- Creative and Media Tools ---

echo "--- Installing creative and media tools ---"
sudo apt-get install -y blender gimp inkscape kdenlive audacity calibre

# --- File Transfer ---

echo "--- Installing file transfer tools ---"
sudo apt-get install -y filezilla transmission

# --- Network Diagnostics ---

echo "--- Installing network diagnostics ---"
sudo apt-get install -y wireshark mtr speedtest-cli iftop nethogs

echo "other_tools_and_software.sh complete."
