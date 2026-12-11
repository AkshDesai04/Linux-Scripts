#!/usr/bin/env bash
# Development infrastructure: containers, databases, local LLM runtime,
# virtualisation and media tooling.

category dev_env 'Development environment'

# --- Docker ---
# https://docs.docker.com/engine/install/ubuntu/

component docker on 'Docker Engine with Buildx and Compose plugins'

advise_docker() {
    if (( SYS_IS_WSL && ! SYS_HAS_SYSTEMD )); then
        discourage 'WSL without systemd; Docker Desktop is the usual choice'
    elif (( SYS_IS_CONTAINER )); then
        discourage 'running inside a container'
    fi
}

installed_docker() { pkg_installed docker-ce; }

install_docker() {
    local base="https://download.docker.com/linux/$SYS_REPO_DISTRO"
    if ! url_exists "$base/dists/$SYS_CODENAME/Release"; then
        error "Docker publishes no packages for '$SYS_CODENAME' yet"
        return 1
    fi
    apt_add_repo docker "$base/gpg" "$base $SYS_CODENAME stable"
    apt_install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    sudo usermod -aG docker "$USER"
    try service_enable docker
    note 'Docker: log out and back in (or reboot) to run docker without sudo.'
}

# --- Redis ---
# https://redis.io/docs/latest/operate/oss_and_stack/install/install-redis/install-redis-on-linux/

component redis on 'Redis server, enabled at boot'

installed_redis() { have redis-server; }

install_redis() {
    if url_exists "https://packages.redis.io/deb/dists/$SYS_CODENAME/InRelease"; then
        apt_add_repo redis https://packages.redis.io/gpg \
            "https://packages.redis.io/deb $SYS_CODENAME main"
        apt_install redis
    else
        note "redis.io has no repository for '$SYS_CODENAME'; installed the distribution's Redis instead."
        apt_install redis-server
    fi
    try service_enable redis-server
}

# --- SQL databases ---

apt_component postgresql on 'PostgreSQL server' postgresql postgresql-contrib
apt_component mysql on 'MySQL server' mysql-server

# https://www.pgadmin.org/download/pgadmin-4-apt/
component pgadmin on 'pgAdmin 4 desktop app for PostgreSQL'

advise_pgadmin() { need_gui; need_arch amd64 arm64; }

installed_pgadmin() { pkg_installed pgadmin4-desktop || pkg_installed pgadmin4; }

install_pgadmin() {
    local base="https://ftp.postgresql.org/pub/pgadmin/pgadmin4/apt/$SYS_CODENAME"
    if ! url_exists "$base/dists/pgadmin4/InRelease"; then
        error "pgAdmin publishes no packages for '$SYS_CODENAME' yet"
        return 1
    fi
    apt_add_repo pgadmin4 https://www.pgadmin.org/static/packages_pgadmin_org.pub "$base pgadmin4 main"
    # Desktop mode only; the "pgadmin4" metapackage would also set up Apache.
    apt_install pgadmin4-desktop
}

# --- API client ---

component postman on 'Postman API client (snap)'

advise_postman() { need_gui; need_snap; }

installed_postman() { snap_installed postman; }

install_postman() { snap_install postman; }

# --- Ollama ---
# https://ollama.com/download/linux

component ollama on 'Ollama local LLM runtime (models are not downloaded)'

advise_ollama() {
    if (( SYS_RAM_GB < 8 )); then
        discourage "only ${SYS_RAM_GB} GB RAM; local models need 8 GB or more"
    elif (( SYS_HAS_NVIDIA )); then
        recommend 'NVIDIA GPU available for acceleration'
    fi
}

installed_ollama() { have ollama; }

install_ollama() {
    run_remote_script https://ollama.com/install.sh sh
    note 'Ollama installed without models. Pull one with: ollama pull <model> (or run ollama_model_pulls.sh).'
}

# --- Virtualisation and compatibility ---

apt_component virtualbox on 'VirtualBox' virtualbox

advise_virtualbox() {
    need_gui
    need_arch amd64
    not_in_vm
}

apt_component wine on 'Wine, runs Windows programs' 'wine|wine64'

advise_wine() { need_gui; need_arch amd64; }

apt_component ffmpeg on 'FFmpeg audio/video toolkit' ffmpeg
