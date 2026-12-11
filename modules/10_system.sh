#!/usr/bin/env bash
# System foundation: package upgrades, essentials and hardware drivers.

category system 'System foundation'

# --- Package upgrade ---

component system_update on 'Refresh package lists and upgrade installed packages'

install_system_update() {
    apt_invalidate
    apt_update
    sudo "${APT_ENV[@]}" apt-get upgrade "${APT_OPTS[@]}"
    sudo "${APT_ENV[@]}" apt-get autoremove "${APT_OPTS[@]}"
}

# --- Essentials everything else builds on ---

apt_component base_packages on 'Essentials: git, curl, wget, gnupg, zip/unzip, jq, pipx' \
    git curl wget ca-certificates gnupg unzip zip tar lsb-release jq pipx \
    software-properties-common apt-transport-https

# --- NVIDIA driver ---

component nvidia_drivers off 'Proprietary NVIDIA driver (via ubuntu-drivers)'

advise_nvidia_drivers() {
    need_ubuntu
    if (( ! SYS_HAS_NVIDIA )); then
        unsupported 'no NVIDIA GPU detected'
    elif (( SYS_IS_VM || SYS_IS_WSL || SYS_IS_CONTAINER )); then
        unsupported "not applicable inside $SYS_VIRT"
    else
        recommend 'NVIDIA GPU detected'
    fi
}

installed_nvidia_drivers() { have nvidia-smi; }

install_nvidia_drivers() {
    apt_install ubuntu-drivers-common
    sudo "${APT_ENV[@]}" ubuntu-drivers install
    note 'NVIDIA driver installed: reboot to load it (with Secure Boot you may be asked to enrol a key).'
}
