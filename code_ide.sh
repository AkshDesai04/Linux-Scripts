#!/bin/bash
# Installs code editors and IDEs: Visual Studio Code, PyCharm, and Cursor.

set +e

echo "=== Installing Code Editors and IDEs ==="

echo "--- Installing PyCharm Community ---"
sudo snap install pycharm-community --classic

echo "--- Installing Visual Studio Code ---"
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > packages.microsoft.gpg
sudo install -o root -g root -m 644 packages.microsoft.gpg /etc/apt/trusted.gpg.d/
sudo sh -c 'echo "deb [arch=amd64,arm64,armhf signed-by=/etc/apt/trusted.gpg.d/packages.microsoft.gpg] https://packages.microsoft.com/repos/code stable main" > /etc/apt/sources.list.d/vscode.list'
rm -f packages.microsoft.gpg
sudo apt-get update
sudo apt-get install -y code

echo "--- Installing Cursor ---"
wget "https://download.cursor.com/linux/deb/x64/latest" -O cursor.deb
sudo dpkg -i cursor.deb
sudo apt-get install -f -y
rm -f cursor.deb

echo "code_ide.sh complete."