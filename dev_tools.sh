#!/bin/bash
# Installs core development tools, debuggers, and shell utilities.

set +e

echo "=== Installing Development Tools ==="

echo "--- Installing core development utilities ---"
sudo apt-get install -y git curl wget unzip zip tar autoconf libtool \
    pkg-config gdb lldb valgrind nasm neovim apt-transport-https gnupg

echo "--- Installing debugging and analysis tools ---"
sudo apt-get install -y strace ltrace shellcheck radare2

echo "--- Installing diff and HTTP tools ---"
sudo apt-get install -y meld httpie

echo "--- Installing thefuck via pipx ---"
sudo apt-get install -y pipx
pipx install thefuck

echo "--- Installing zoxide ---"
curl -sS https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash

echo "--- Installing lazydocker ---"
curl https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh | bash

echo "dev_tools.sh complete."