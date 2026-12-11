#!/usr/bin/env bash
# System detection. Populates SYS_* variables that modules use to decide what
# is supported and what to recommend. Every probe degrades gracefully so that
# --list and --dry-run work on any machine.

detect_system() {
    # --- Distribution ---
    SYS_OS_ID=unknown SYS_OS_LIKE='' SYS_OS_NAME='Unknown OS' SYS_OS_VERSION='' SYS_CODENAME=''
    if [[ -r /etc/os-release ]]; then
        # shellcheck disable=SC1091
        SYS_OS_ID=$(. /etc/os-release && echo "${ID:-unknown}")
        SYS_OS_LIKE=$(. /etc/os-release && echo "${ID_LIKE:-}")
        SYS_OS_NAME=$(. /etc/os-release && echo "${PRETTY_NAME:-$ID}")
        SYS_OS_VERSION=$(. /etc/os-release && echo "${VERSION_ID:-}")
        # Derivatives (Mint, Pop!_OS, ...) expose the Ubuntu base they track.
        SYS_CODENAME=$(. /etc/os-release && echo "${UBUNTU_CODENAME:-${VERSION_CODENAME:-}}")
    fi

    SYS_IS_UBUNTU=0 SYS_IS_DEBIAN_FAMILY=0 SYS_REPO_DISTRO=''
    if [[ "$SYS_OS_ID" == ubuntu || " $SYS_OS_LIKE " == *" ubuntu "* ]]; then
        SYS_IS_UBUNTU=1 SYS_IS_DEBIAN_FAMILY=1 SYS_REPO_DISTRO=ubuntu
    elif [[ "$SYS_OS_ID" == debian || " $SYS_OS_LIKE " == *" debian "* ]]; then
        SYS_IS_DEBIAN_FAMILY=1 SYS_REPO_DISTRO=debian
    fi

    # --- Architecture (Debian naming: amd64, arm64, ...) ---
    if have dpkg; then
        SYS_ARCH=$(dpkg --print-architecture)
    else
        case "$(uname -m)" in
            x86_64) SYS_ARCH=amd64 ;;
            aarch64 | arm64) SYS_ARCH=arm64 ;;
            *) SYS_ARCH=$(uname -m) ;;
        esac
    fi

    # --- Virtualisation ---
    SYS_IS_WSL=0 SYS_IS_VM=0 SYS_IS_CONTAINER=0 SYS_VIRT=none
    grep -qi microsoft /proc/version 2> /dev/null && SYS_IS_WSL=1
    if have systemd-detect-virt; then
        SYS_VIRT=$(systemd-detect-virt 2> /dev/null || true)
        SYS_VIRT=${SYS_VIRT:-none}
        systemd-detect-virt --quiet --vm 2> /dev/null && SYS_IS_VM=1
        systemd-detect-virt --quiet --container 2> /dev/null && SYS_IS_CONTAINER=1
    fi
    (( SYS_IS_WSL )) && SYS_VIRT=wsl

    # --- Init system and package tooling ---
    SYS_HAS_SYSTEMD=0
    [[ -d /run/systemd/system ]] && SYS_HAS_SYSTEMD=1
    SYS_HAS_SNAP=0
    have snap && SYS_HAS_SNAP=1

    # --- Desktop ---
    SYS_DESKTOP=${XDG_CURRENT_DESKTOP:-}
    SYS_HAS_GUI=0 SYS_IS_GNOME=0 SYS_GNOME_VERSION=0
    if [[ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}${SYS_DESKTOP}" ]] || have gnome-shell; then
        SYS_HAS_GUI=1
    fi
    if [[ "${SYS_DESKTOP,,}" == *gnome* ]] && have gsettings; then
        SYS_IS_GNOME=1
    fi
    if have gnome-shell; then
        SYS_GNOME_VERSION=$(gnome-shell --version 2> /dev/null | grep -oE '[0-9]+' | head -n1)
        SYS_GNOME_VERSION=${SYS_GNOME_VERSION:-0}
    fi

    # --- Hardware ---
    SYS_IS_LAPTOP=0
    # A guest sees the host's battery, so only trust it on real hardware.
    if [[ "$SYS_VIRT" == none ]] && compgen -G '/sys/class/power_supply/BAT*' > /dev/null; then
        SYS_IS_LAPTOP=1
    fi

    SYS_HAS_NVIDIA=0
    # 0x10de is NVIDIA's PCI vendor id; reading sysfs avoids needing lspci.
    if grep -qsi '^0x10de$' /sys/bus/pci/devices/*/vendor 2> /dev/null; then
        SYS_HAS_NVIDIA=1
    fi

    SYS_RAM_GB=0
    if [[ -r /proc/meminfo ]]; then
        SYS_RAM_GB=$(awk '/^MemTotal:/ { printf "%d", ($2 + 524288) / 1048576 }' /proc/meminfo)
    fi
    SYS_DISK_FREE_GB=$(df -Pk / 2> /dev/null | awk 'NR == 2 { printf "%d", $4 / 1048576 }')
    SYS_DISK_FREE_GB=${SYS_DISK_FREE_GB:-0}
    SYS_CPU_CORES=$(nproc 2> /dev/null || echo 1)
}

# print_system_summary  — one screen describing what was detected.
print_system_summary() {
    local gui='none (headless)' hw=desktop gpu='no NVIDIA GPU'
    (( SYS_HAS_GUI )) && gui=${SYS_DESKTOP:-display available, no desktop environment}
    (( SYS_IS_GNOME )) && gui="GNOME ${SYS_GNOME_VERSION}"
    (( SYS_IS_LAPTOP )) && hw=laptop
    [[ "$SYS_VIRT" != none ]] && hw="virtual ($SYS_VIRT)"
    (( SYS_HAS_NVIDIA )) && gpu='NVIDIA GPU'

    heading 'Detected system'
    printf '  %-10s %s (%s)\n' 'OS' "$SYS_OS_NAME" "$SYS_ARCH"
    printf '  %-10s %s\n' 'Desktop' "$gui"
    printf '  %-10s %s, %s cores, %s GB RAM, %s\n' 'Hardware' "$hw" "$SYS_CPU_CORES" "$SYS_RAM_GB" "$gpu"
    printf '  %-10s %s GB free on /\n' 'Disk' "$SYS_DISK_FREE_GB"
}

# preflight_checks  — hard requirements and soft warnings before installing.
preflight_checks() {
    if (( ! SYS_IS_DEBIAN_FAMILY )) || ! have apt-get; then
        die "This script supports Ubuntu and Debian-based systems only (found: $SYS_OS_NAME)."
    fi
    if (( EUID == 0 )); then
        die 'Run this as your normal user, not root. It calls sudo when needed, and desktop settings must apply to your account.'
    fi
    have sudo || die 'sudo is required.'

    (( SYS_IS_UBUNTU )) || warn "Tested on Ubuntu; $SYS_OS_NAME may need adjustments."
    (( SYS_DISK_FREE_GB < 15 )) && warn "Only ${SYS_DISK_FREE_GB} GB free on /. A full install needs roughly 15-25 GB."

    if ! timeout 10 bash -c 'exec 3<>/dev/tcp/archive.ubuntu.com/80' 2> /dev/null &&
        ! timeout 10 bash -c 'exec 3<>/dev/tcp/deb.debian.org/80' 2> /dev/null; then
        die 'No internet connection detected.'
    fi
    return 0
}
