#!/usr/bin/env bash
# Programming languages, runtimes and their package managers.

category languages 'Languages & runtimes'

apt_component lang_c on 'C/C++ toolchain: gcc, g++, clang, make, cmake' \
    build-essential gcc g++ make cmake clang automake

# --- Python ---

component lang_python on 'Python 3 with pip, venv and pipx'

installed_lang_python() { _all_pkgs_installed python3 python3-pip python3-venv pipx; }

install_lang_python() {
    apt_install python3 python3-pip python3-venv python3-dev pipx
    try pipx ensurepath
}

# https://docs.astral.sh/uv/getting-started/installation/
component uv on 'uv, fast Python package and project manager'

installed_uv() { have uv || [[ -x "$HOME/.local/bin/uv" ]]; }

install_uv() {
    run_remote_script https://astral.sh/uv/install.sh sh
}

# --- JVM, Go, Ruby, PHP ---

apt_component lang_java on 'Java (default OpenJDK)' default-jdk
apt_component lang_go on 'Go' golang-go
apt_component lang_ruby on 'Ruby' ruby-full
# php-cli rather than the "php" metapackage, which drags in Apache.
apt_component lang_php on 'PHP (command line)' php-cli

# --- Rust ---
# https://www.rust-lang.org/tools/install

component lang_rust on 'Rust via rustup (rustc, cargo)'

installed_lang_rust() { have rustc || [[ -x "$HOME/.cargo/bin/rustc" ]]; }

install_lang_rust() {
    run_remote_script https://sh.rustup.rs sh -y
    note 'Rust installed: open a new terminal (or run: source ~/.cargo/env) to use cargo.'
}

# --- Node.js ---
# https://github.com/nvm-sh/nvm#installing-and-updating

NVM_FALLBACK_VERSION=v0.40.3

component lang_node on 'Node.js LTS and npm via nvm'

installed_lang_node() { have node || [[ -s "${NVM_DIR:-$HOME/.nvm}/nvm.sh" ]]; }

install_lang_node() {
    # nvm is not written for `set -e`; check each step explicitly instead.
    set +e
    local tag
    tag=$(curl "${CURL_OPTS[@]}" https://api.github.com/repos/nvm-sh/nvm/releases/latest |
        grep -oE '"tag_name": *"[^"]+"' | cut -d'"' -f4)
    tag=${tag:-$NVM_FALLBACK_VERSION}
    step "Installing nvm $tag"
    run_remote_script "https://raw.githubusercontent.com/nvm-sh/nvm/$tag/install.sh" bash || return 1
    load_nvm
    have nvm || { error 'nvm did not load'; return 1; }
    nvm install --lts || return 1
    nvm alias default 'lts/*' || return 1
    note 'Node.js installed with nvm: open a new terminal to use node and npm.'
}

# --- JSON/YAML command-line processors ---
# https://github.com/mikefarah/yq#install

component yq on 'yq, YAML/JSON/XML processor'

advise_yq() { need_arch amd64 arm64; }

installed_yq() { have yq; }

install_yq() {
    local dir
    dir=$(make_tmpdir)
    download "https://github.com/mikefarah/yq/releases/latest/download/yq_linux_$SYS_ARCH" "$dir/yq"
    sudo install -m 0755 "$dir/yq" /usr/local/bin/yq
    rm -rf "$dir"
}

component fx on 'fx, interactive JSON viewer' requires=lang_node

installed_fx() { load_nvm; have fx; }

install_fx() { npm_global fx; }
