#!/usr/bin/env bash
# Package-management helpers: apt, snap, .deb downloads, third-party apt
# repositories, npm and pipx. All of them are safe to call repeatedly.

APT_ENV=(DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a)
APT_OPTS=(-y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold)
CURL_OPTS=(--fail --location --silent --show-error --retry 3 --retry-delay 2 --connect-timeout 20)

# --- Queries ---

# pkg_installed <package>
pkg_installed() {
    dpkg-query -W -f='${Status}' "$1" 2> /dev/null | grep -q 'ok installed'
}

# pkg_available <package>  — true when apt has an installable candidate.
pkg_available() {
    apt-cache policy "$1" 2> /dev/null | grep -q 'Candidate: [^(]'
}

snap_installed() { have snap && snap list "$1" > /dev/null 2>&1; }

# --- apt ---

# apt_update  — refreshes package lists at most once until a repo is added.
apt_update() {
    local stamp="${STATE_DIR:-/tmp}/apt-updated"
    [[ -e "$stamp" ]] && return 0
    step 'Refreshing package lists'
    sudo "${APT_ENV[@]}" apt-get update || return 1
    touch "$stamp"
}

apt_invalidate() { rm -f "${STATE_DIR:-/tmp}/apt-updated"; }

# apt_install <package...>
# Each argument may list alternatives separated by '|' (first available wins),
# which absorbs renames between Ubuntu releases, e.g. "fastfetch|neofetch".
# Packages missing from this release are skipped with a warning instead of
# failing the whole batch.
apt_install() {
    apt_update || return 1
    local spec choice picked to_install=() missing=()
    for spec in "$@"; do
        picked=''
        local IFS='|'
        for choice in $spec; do
            if pkg_installed "$choice" || pkg_available "$choice"; then
                picked=$choice
                break
            fi
        done
        unset IFS
        if [[ -n "$picked" ]]; then
            to_install+=("$picked")
        else
            missing+=("$spec")
        fi
    done

    (( ${#missing[@]} )) && note "Not available on $SYS_OS_NAME, skipped: ${missing[*]}"
    (( ${#to_install[@]} )) || return 0
    sudo "${APT_ENV[@]}" apt-get install "${APT_OPTS[@]}" "${to_install[@]}"
}

# debconf_set <package> <question> <type> <value>  — pre-answers a prompt.
debconf_set() {
    echo "$1 $2 $3 $4" | sudo debconf-set-selections
}

# --- Downloads ---

# download <url> <destination>
download() {
    curl "${CURL_OPTS[@]}" -o "$2" "$1"
}

# make_tmpdir  — prints a fresh world-readable temp dir under the run's state
# dir (apt's sandbox user must be able to read downloaded .deb files).
make_tmpdir() {
    local dir
    dir=$(mktemp -d "${STATE_DIR:-/tmp}/dl.XXXXXX") || return 1
    chmod 755 "$dir"
    echo "$dir"
}

# deb_install_url <url> <name>
# Downloads a .deb and installs it through apt so dependencies are resolved.
deb_install_url() {
    local url=$1 name=$2 dir
    [[ -n "$url" ]] || { error "no download URL for $name"; return 1; }
    apt_update || return 1
    dir=$(make_tmpdir) || return 1
    step "Downloading $name"
    download "$url" "$dir/$name.deb" || return 1
    sudo "${APT_ENV[@]}" apt-get install "${APT_OPTS[@]}" "$dir/$name.deb"
    local rc=$?
    rm -rf "$dir"
    return $rc
}

# run_remote_script <url> <interpreter> [args...]
# Downloads an installer completely before running it, so a dropped connection
# can never execute half a script.
run_remote_script() {
    local url=$1 interp=$2 dir
    shift 2
    dir=$(make_tmpdir) || return 1
    download "$url" "$dir/install.sh" || return 1
    "$interp" "$dir/install.sh" "$@"
    local rc=$?
    rm -rf "$dir"
    return $rc
}

# github_latest_asset <owner/repo> <regex>
# Prints the download URL of the first asset in the latest release whose URL
# matches the regex.
github_latest_asset() {
    curl "${CURL_OPTS[@]}" "https://api.github.com/repos/$1/releases/latest" |
        grep -oE '"browser_download_url": *"[^"]+"' | cut -d'"' -f4 | grep -E "$2" | head -n1
}

# url_exists <url>
url_exists() {
    curl --fail --silent --location --head --connect-timeout 15 -o /dev/null "$1"
}

# --- Third-party apt repositories ---

# apt_add_repo <name> <key-url> <repo-spec>
# Installs the signing key to /etc/apt/keyrings/<name>.gpg and writes
# /etc/apt/sources.list.d/<name>.list (overwriting, never appending).
# repo-spec is everything after the options block, e.g.
#   "https://download.docker.com/linux/ubuntu noble stable"
apt_add_repo() {
    local name=$1 key_url=$2 spec=$3 dir keyring="/etc/apt/keyrings/$1.gpg"
    dir=$(make_tmpdir) || return 1
    download "$key_url" "$dir/key" || return 1
    # Keys are published either ASCII-armoured or binary; normalise to binary.
    if grep -q 'BEGIN PGP PUBLIC KEY BLOCK' "$dir/key"; then
        gpg --dearmor < "$dir/key" > "$dir/key.gpg" || return 1
    else
        cp "$dir/key" "$dir/key.gpg"
    fi
    sudo install -m 0755 -d /etc/apt/keyrings || return 1
    sudo install -m 0644 "$dir/key.gpg" "$keyring" || return 1
    echo "deb [arch=$SYS_ARCH signed-by=$keyring] $spec" |
        sudo tee "/etc/apt/sources.list.d/$name.list" > /dev/null || return 1
    rm -rf "$dir"
    apt_invalidate
}

# apt_remove_repo <name>  — undoes apt_add_repo (used when a repo turns out
# not to support this release).
apt_remove_repo() {
    sudo rm -f "/etc/apt/sources.list.d/$1.list" "/etc/apt/keyrings/$1.gpg"
    apt_invalidate
}

# --- snap ---

# snap_install <name> [snap options...]
snap_install() {
    local name=$1
    shift
    have snap || { error "snapd is not available; cannot install $name"; return 1; }
    snap_installed "$name" && { info "$name is already installed"; return 0; }
    sudo snap install "$name" "$@"
}

# --- Language package managers ---

# load_nvm  — makes an nvm-managed node/npm available in the current shell.
load_nvm() {
    export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
    [[ -s "$NVM_DIR/nvm.sh" ]] || return 0
    # nvm.sh is not `set -e` clean, so errexit is suspended while it loads.
    local errexit=0
    [[ $- == *e* ]] && errexit=1
    set +e
    # shellcheck disable=SC1091
    . "$NVM_DIR/nvm.sh"
    (( errexit )) && set -e
    return 0
}

# npm_global <package...>
# Uses the user's nvm-managed npm when present, otherwise the system npm.
npm_global() {
    load_nvm
    have npm || { error 'npm is not installed'; return 1; }
    if [[ "$(command -v npm)" == "$HOME"/* ]]; then
        npm install -g "$@"
    else
        sudo npm install -g "$@"
    fi
}

# pipx_install <package> [pipx options...]
pipx_install() {
    have pipx || apt_install pipx || return 1
    ensure_local_bin
    if pipx list --short 2> /dev/null | grep -q "^$1 "; then
        info "$1 is already installed"
        return 0
    fi
    pipx install "$@"
}

# --- Services ---

# service_enable <unit>  — enables and starts a unit when systemd is running.
service_enable() {
    if (( SYS_HAS_SYSTEMD )); then
        sudo systemctl enable --now "$1"
    else
        note "systemd is not running; start '$1' manually."
    fi
}
