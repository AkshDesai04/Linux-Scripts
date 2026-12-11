#!/usr/bin/env bash
# Code editors and IDEs.

category ides 'Editors & IDEs'

# --- Visual Studio Code ---
# https://code.visualstudio.com/docs/setup/linux
# Installing the official .deb also registers Microsoft's apt repository, so
# later updates arrive through apt.

component vscode on 'Visual Studio Code'

advise_vscode() { need_gui; need_arch amd64 arm64; }

installed_vscode() { pkg_installed code; }

install_vscode() {
    local os=linux-deb-x64
    [[ "$SYS_ARCH" == arm64 ]] && os=linux-deb-arm64
    debconf_set code code/add-microsoft-repo boolean true
    deb_install_url "https://code.visualstudio.com/sha/download?build=stable&os=$os" code
    apt_invalidate
}

# --- PyCharm ---

component pycharm on 'PyCharm Community (snap)'

advise_pycharm() { need_gui; need_snap; need_arch amd64 arm64; }

installed_pycharm() { snap_installed pycharm-community || snap_installed pycharm; }

install_pycharm() { snap_install pycharm-community --classic; }

# --- Cursor ---
# https://cursor.com/docs/downloads

component cursor on 'Cursor AI code editor'

advise_cursor() { need_gui; need_arch amd64 arm64; }

installed_cursor() { pkg_installed cursor; }

install_cursor() {
    local platform=linux-x64-deb
    [[ "$SYS_ARCH" == arm64 ]] && platform=linux-arm64-deb
    deb_install_url "https://api2.cursor.sh/updates/download/golden/$platform/cursor/latest" cursor
    apt_invalidate
}
