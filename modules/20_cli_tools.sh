#!/usr/bin/env bash
# Command-line utilities: monitoring, networking, file tools, system utilities.

category cli 'Command-line & system tools'

apt_component monitoring on 'System monitors: htop, btop, atop, glances, iotop' \
    htop atop btop glances iotop

# --- Laptop power tools ---

apt_component power_tools off 'Battery and power tools: powertop, acpi' powertop acpi

advise_power_tools() {
    if (( SYS_IS_LAPTOP )); then
        recommend 'battery detected'
    fi
}

# --- Networking ---

apt_component network_tools on 'Network tools: nmap, traceroute, dig, mtr, iftop, nethogs, speedtest' \
    net-tools nmap traceroute dnsutils 'mtr-tiny|mtr' iftop nethogs speedtest-cli

component ssh_server on 'OpenSSH server, enabled at boot (allows remote logins)'

advise_ssh_server() {
    if (( SYS_IS_WSL || SYS_IS_CONTAINER )); then
        discourage "running inside $SYS_VIRT"
    fi
}

installed_ssh_server() { pkg_installed openssh-server; }

install_ssh_server() {
    apt_install openssh-server
    try service_enable ssh
    # Keep SSH reachable when the firewall is already switched on.
    if have ufw && sudo ufw status 2> /dev/null | grep -q '^Status: active'; then
        try sudo ufw allow OpenSSH
    fi
    note 'SSH server is running. Consider key-only logins: set "PasswordAuthentication no" in /etc/ssh/sshd_config.'
}

# --- File and search tools ---

FILE_TOOLS_PKGS=(ncdu tree ranger mc bat ripgrep fzf silversearcher-ag fd-find
    eza lsd duf jq xclip 'tealdeer|tldr')

component file_tools on 'File and search tools: ripgrep, fzf, bat, fd, eza, lsd, duf, ncdu, tldr'

installed_file_tools() { _all_pkgs_installed "${FILE_TOOLS_PKGS[@]}" && have bat && have fd; }

install_file_tools() {
    apt_install "${FILE_TOOLS_PKGS[@]}"
    # Debian/Ubuntu ship these under different names to avoid clashes.
    if ! have bat && have batcat; then
        sudo ln -sf "$(command -v batcat)" /usr/local/bin/bat
    fi
    if ! have fd && have fdfind; then
        sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd
    fi
}

# --- System utilities ---

apt_component sys_utils on 'Terminal utilities: tmux, inxi, fastfetch' \
    tmux inxi 'fastfetch|neofetch'

apt_component gui_utils on 'Desktop utilities: GParted, Timeshift, BleachBit, Stacer, HardInfo, gedit' \
    gedit gparted timeshift bleachbit stacer 'hardinfo2|hardinfo'

advise_gui_utils() { need_gui; }

# --- Hardware sensors ---

component sensors on 'lm-sensors with automatic sensor detection'

advise_sensors() { not_in_vm; }

installed_sensors() { pkg_installed lm-sensors; }

install_sensors() {
    apt_install lm-sensors
    # --auto answers every question with the safe default.
    try sudo sensors-detect --auto
}
