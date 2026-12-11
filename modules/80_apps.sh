#!/usr/bin/env bash
# Desktop applications and AI command-line assistants.

# ============================================================================
category apps 'Productivity & communication'
# ============================================================================

# --- Google Chrome ---

component chrome on 'Google Chrome'

advise_chrome() { need_gui; need_arch amd64; }

installed_chrome() { pkg_installed google-chrome-stable; }

install_chrome() {
    deb_install_url https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb chrome
    apt_invalidate
}

# --- Office and diagrams ---

apt_component libreoffice on 'LibreOffice office suite' libreoffice
advise_libreoffice() { need_gui; }

component drawio on 'draw.io Desktop diagram editor'

advise_drawio() { need_gui; need_arch amd64 arm64; }

installed_drawio() { pkg_installed draw.io || pkg_installed drawio; }

install_drawio() {
    local url
    url=$(github_latest_asset jgraph/drawio-desktop "drawio-$SYS_ARCH-[0-9.]+\\.deb\$")
    deb_install_url "$url" drawio
}

# --- Media ---

apt_component vlc on 'VLC media player' vlc
advise_vlc() { need_gui; }

component obs on 'OBS Studio (official PPA on Ubuntu)'

advise_obs() { need_gui; }

installed_obs() { pkg_installed obs-studio; }

install_obs() {
    local ppa=https://ppa.launchpadcontent.net/obsproject/obs-studio/ubuntu
    if (( SYS_IS_UBUNTU )) && have add-apt-repository && url_exists "$ppa/dists/$SYS_CODENAME/Release"; then
        sudo add-apt-repository -y ppa:obsproject/obs-studio
        apt_invalidate
    else
        info 'OBS PPA not available for this release; using the distribution package.'
    fi
    apt_install obs-studio
}

# --- Communication ---

component zoom on 'Zoom'

advise_zoom() { need_gui; need_arch amd64; }

installed_zoom() { pkg_installed zoom; }

install_zoom() { deb_install_url https://zoom.us/client/latest/zoom_amd64.deb zoom; }

component slack on 'Slack (snap)'

advise_slack() { need_gui; need_snap; need_arch amd64; }

installed_slack() { snap_installed slack; }

install_slack() { snap_install slack; }

# --- Remote desktop ---

apt_component remmina on 'Remmina remote desktop client (RDP, VNC, SSH)' remmina
advise_remmina() { need_gui; }

# https://deb.anydesk.com/howto.html
component anydesk on 'AnyDesk remote desktop'

advise_anydesk() { need_gui; need_arch amd64 arm64; }

installed_anydesk() { pkg_installed anydesk; }

install_anydesk() {
    apt_add_repo anydesk-stable https://keys.anydesk.com/repos/DEB-GPG-KEY \
        'https://deb.anydesk.com all main'
    apt_install anydesk
}

# --- File transfer ---

apt_component qbittorrent on 'qBittorrent' qbittorrent
advise_qbittorrent() { need_gui; }

apt_component transmission on 'Transmission BitTorrent client' 'transmission-gtk|transmission'
advise_transmission() { need_gui; }

apt_component filezilla on 'FileZilla FTP/SFTP client' filezilla
advise_filezilla() { need_gui; }

# --- Packet capture ---

component wireshark on 'Wireshark (your user may capture packets without sudo)'

advise_wireshark() { need_gui; }

installed_wireshark() { pkg_installed wireshark; }

install_wireshark() {
    # Pre-answer the "allow non-superusers to capture packets?" dialog.
    debconf_set wireshark-common wireshark-common/install-setuid boolean true
    apt_install wireshark
    try sudo usermod -aG wireshark "$USER"
}

# ============================================================================
category creative 'Creative & media production'
# ============================================================================

# Large downloads: recommended only when there is comfortable disk space.
_advise_creative() {
    need_gui
    if (( SYS_DISK_FREE_GB < 25 )); then
        discourage "only ${SYS_DISK_FREE_GB} GB free"
    fi
}

apt_component gimp on 'GIMP image editor' gimp
apt_component inkscape on 'Inkscape vector graphics' inkscape
apt_component blender on 'Blender 3D suite' blender
apt_component kdenlive on 'Kdenlive video editor' kdenlive
apt_component audacity on 'Audacity audio editor' audacity
apt_component calibre on 'Calibre e-book manager' calibre

advise_gimp() { _advise_creative; }
advise_inkscape() { _advise_creative; }
advise_blender() { _advise_creative; }
advise_kdenlive() { _advise_creative; }
advise_audacity() { _advise_creative; }
advise_calibre() { _advise_creative; }

# ============================================================================
category ai 'AI command-line assistants'
# ============================================================================

# https://github.com/google-gemini/gemini-cli
component gemini_cli on 'Gemini CLI' requires=lang_node

installed_gemini_cli() { load_nvm; have gemini; }

install_gemini_cli() { npm_global @google/gemini-cli; }

# https://docs.claude.com/en/docs/claude-code/setup
component claude_code on 'Claude Code'

advise_claude_code() { need_arch amd64 arm64; }

installed_claude_code() { have claude || [[ -x "$HOME/.local/bin/claude" ]]; }

install_claude_code() {
    run_remote_script https://claude.ai/install.sh bash
}
