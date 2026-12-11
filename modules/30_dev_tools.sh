#!/usr/bin/env bash
# Development tooling: debuggers, analysers, GitHub CLI and shell helpers.

category dev_tools 'Development tools'

apt_component dev_core on 'Build helpers, debuggers and analysers: gdb, lldb, valgrind, strace, shellcheck, neovim, httpie' \
    autoconf libtool pkg-config gdb lldb valgrind nasm neovim strace ltrace \
    shellcheck radare2 httpie

apt_component meld on 'Meld visual diff and merge tool' meld
advise_meld() { need_gui; }

# --- GitHub CLI ---
# https://github.com/cli/cli/blob/trunk/docs/install_linux.md

component gh on 'GitHub CLI (gh)'

installed_gh() { have gh; }

install_gh() {
    apt_add_repo github-cli \
        https://cli.github.com/packages/githubcli-archive-keyring.gpg \
        'https://cli.github.com/packages stable main'
    apt_install gh
}

# --- zoxide ---
# https://github.com/ajeetdsouza/zoxide#installation

component zoxide on 'zoxide, a smarter cd (adds shell init to ~/.bashrc)'

installed_zoxide() { have zoxide || [[ -x "$HOME/.local/bin/zoxide" ]]; }

install_zoxide() {
    run_remote_script https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh sh
    bashrc_add zoxide 'command -v zoxide > /dev/null && eval "$(zoxide init bash)"'
}

# --- thefuck ---

component thefuck on 'thefuck, corrects the previous command (adds alias to ~/.bashrc)'

installed_thefuck() { have thefuck || [[ -x "$HOME/.local/bin/thefuck" ]]; }

install_thefuck() {
    # The distro package carries the patches needed for Python 3.12+, where
    # the upstream PyPI release no longer imports.
    apt_update
    if pkg_available thefuck; then
        apt_install thefuck
    else
        pipx_install thefuck
    fi
    bashrc_add thefuck 'command -v thefuck > /dev/null && eval "$(thefuck --alias)"'
}

# --- lazydocker ---
# https://github.com/jesseduffield/lazydocker#installation

component lazydocker on 'lazydocker, terminal UI for Docker'

installed_lazydocker() { have lazydocker || [[ -x "$HOME/.local/bin/lazydocker" ]]; }

install_lazydocker() {
    run_remote_script \
        https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh bash
}
