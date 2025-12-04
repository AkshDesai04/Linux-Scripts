#!/bin/bash

set +e

source "$(dirname "${BASH_SOURCE[0]}")/../lib/utils.sh"

install_packages "Development Tools" \
  git \
  curl \
  wget \
  unzip \
  zip \
  tar \
  autoconf \
  libtool \
  pkg-config \
  gdb \
  lldb \
  valgrind \
  nasm \
  neovim \
  apt-transport-https \
  gnupg \
  strace \
  ltrace \
  shellcheck \
  radare2 \
  meld \
  httpie

log "Installing thefuck"
sudo pip3 install thefuck

log "Installing zoxide"
curl -sS https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash

log "Installing lazydocker"
curl https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh | bash
