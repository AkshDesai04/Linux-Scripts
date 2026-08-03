#!/bin/bash
# Installs productivity and communication software: browsers, office suite,
# media players, video conferencing, and messaging.

set +e

echo "=== Installing Productivity Tools ==="

# --- Web Browsers ---

echo "--- Installing Google Chrome ---"
wget https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
sudo dpkg -i google-chrome-stable_current_amd64.deb
sudo apt-get install -f -y
rm -f google-chrome-stable_current_amd64.deb

# --- Office and Diagramming ---

echo "--- Installing LibreOffice ---"
sudo apt-get install -y libreoffice

echo "--- Installing draw.io ---"
DRAWIO_LATEST_URL=$(curl -s https://api.github.com/repos/jgraph/drawio-desktop/releases/latest | grep "browser_download_url.*-amd64.deb" | cut -d '"' -f 4)
wget "$DRAWIO_LATEST_URL" -O drawio.deb
sudo dpkg -i drawio.deb
sudo apt-get install -f -y
rm -f drawio.deb

# --- CLI Tools ---

echo "--- Installing Gemini CLI ---"
sudo npm install -g @google/gemini-cli

# --- Media ---

echo "--- Installing VLC ---"
sudo snap install vlc

echo "--- Installing OBS Studio ---"
sudo add-apt-repository ppa:obsproject/obs-studio -y
sudo apt-get update
sudo apt-get install -y obs-studio

# --- Communication ---

echo "--- Installing Zoom ---"
wget https://zoom.us/client/latest/zoom_amd64.deb
sudo dpkg -i zoom_amd64.deb
sudo apt-get install -f -y
rm -f zoom_amd64.deb

echo "--- Installing Slack ---"
sudo snap install slack

# --- Downloads ---

echo "--- Installing qBittorrent ---"
sudo apt-get install -y qbittorrent

echo "productivity_tools.sh complete."