#!/bin/bash
# Installs essential Linux command-line utilities, system monitoring tools,
# file managers, and network diagnostics.

set +e

echo "=== Installing Linux Tools ==="

echo "--- Installing system monitoring tools ---"
sudo apt-get install -y htop atop btop glances powertop iotop

echo "--- Installing network tools ---"
sudo apt-get install -y net-tools openssh-server nmap traceroute dnsutils

echo "--- Installing file management and search tools ---"
sudo apt-get install -y ncdu tree ranger mc bat ripgrep fzf silversearcher-ag \
    fd-find eza lsd duf jq xclip tldr

echo "--- Installing system utilities ---"
sudo apt-get install -y gedit tmux neofetch inxi hardinfo stacer bleachbit \
    gparted timeshift

echo "--- Installing lm-sensors ---"
sudo apt-get install -y lm-sensors
# --auto safely detects sensors without prompting to load risky kernel modules
sudo sensors-detect --auto

# On Debian/Ubuntu, 'bat' may be named 'batcat' and 'fd-find' may be 'fdfind'.
# Create symlinks if the standard names aren't available:
#   sudo ln -s /usr/bin/batcat /usr/local/bin/bat
#   sudo ln -s /usr/bin/fdfind /usr/local/bin/fd

echo "linux_tools.sh complete."