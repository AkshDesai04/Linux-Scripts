#!/bin/bash

set +e

source "$(dirname "${BASH_SOURCE[0]}")/../lib/utils.sh"

install_packages "Linux Tools" \
  htop \
  net-tools \
  openssh-server \
  gedit \
  tmux \
  neofetch \
  top \
  iotop \
  lm-sensors \
  atop \
  glances \
  powertop \
  ncdu \
  inxi \
  hardinfo \
  stacer \
  bleachbit \
  tree \
  jq \
  xclip \
  ranger \
  mc \
  bat \
  ripgrep \
  fzf \
  silversearcher-ag \
  tldr \
  gparted \
  timeshift \
  btop \
  nmap \
  traceroute \
  duf \
  eza \
  lsd \
  fd-find \
  dnsutils

log "Configuring lm-sensors"
yes | sudo sensors-detect

# On Debian/Ubuntu, the 'bat' binary is sometimes named 'batcat'
# If 'bat' doesn't work, try 'batcat' or create a symlink:
# sudo ln -s /usr/bin/batcat /usr/local/bin/bat
