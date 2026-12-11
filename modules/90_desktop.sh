#!/usr/bin/env bash
# GNOME desktop personalisation: profile picture, wallpaper, appearance,
# dock, keyboard shortcuts and shell extensions. Settings come from config.sh.

category desktop 'GNOME desktop setup'

# gset <schema[:path]> <key> <value>
# Applies a setting only when the schema and key exist on this GNOME version,
# so newer keys (such as accent-color) are skipped quietly on older releases.
gset() {
    if gsettings list-keys "$1" 2> /dev/null | grep -qx "$2"; then
        try gsettings set "$1" "$2" "$3"
    else
        info "skipping $2 (not available in $1 on this system)"
    fi
}

# resolve_repo_path <path>  — absolute path, relative ones against the repo.
resolve_repo_path() {
    case "$1" in
        /*) echo "$1" ;;
        *) echo "$ROOT_DIR/$1" ;;
    esac
}

# --- Profile picture ---

component profile_picture on "Login profile picture from GitHub avatar (${GITHUB_USER:-unset})"

advise_profile_picture() {
    need_gui
    [[ -n "$GITHUB_USER" ]] || unsupported 'set GITHUB_USER in config.sh'
}

install_profile_picture() {
    local dir
    dir=$(make_tmpdir)
    download "https://github.com/$GITHUB_USER.png?size=512" "$dir/avatar.png"
    # AccountsService copies the file into its own store; ~/.face is the
    # fallback read by display managers that do not use it.
    if ! dbus-send --system --dest=org.freedesktop.Accounts --type=method_call --print-reply \
        "/org/freedesktop/Accounts/User$(id -u)" \
        org.freedesktop.Accounts.User.SetIconFile "string:$dir/avatar.png" > /dev/null; then
        warn 'AccountsService rejected the picture; saved it as ~/.face instead'
        cp "$dir/avatar.png" "$HOME/.face"
    fi
    rm -rf "$dir"
}

# --- Wallpaper ---

component wallpaper on "Desktop wallpaper ($WALLPAPER_FILE)"

advise_wallpaper() {
    need_gnome
    [[ -f "$(resolve_repo_path "$WALLPAPER_FILE")" ]] || unsupported "file not found: $WALLPAPER_FILE"
}

install_wallpaper() {
    local src dest_dir="$HOME/.local/share/backgrounds" dest
    src=$(resolve_repo_path "$WALLPAPER_FILE")
    # Copy it out of the repository so it survives a temporary checkout.
    mkdir -p "$dest_dir"
    dest="$dest_dir/$(basename "$src")"
    cp -f "$src" "$dest"
    gset org.gnome.desktop.background picture-uri "file://$dest"
    gset org.gnome.desktop.background picture-uri-dark "file://$dest"
    gset org.gnome.desktop.background picture-options zoomed
}

# --- Appearance ---

component gnome_appearance on 'Dark mode, 12-hour clock with seconds, teal accent'

advise_gnome_appearance() { need_gnome; }

install_gnome_appearance() {
    gset org.gnome.desktop.interface color-scheme prefer-dark
    gset org.gnome.desktop.interface clock-show-seconds true
    gset org.gnome.desktop.interface clock-format 12h
    gset org.gnome.desktop.interface accent-color teal
}

# --- Dock ---

component gnome_dock on 'Dock: small icons, auto-hide, not full height'

advise_gnome_dock() {
    need_gnome
    gsettings list-keys org.gnome.shell.extensions.dash-to-dock > /dev/null 2>&1 ||
        unsupported 'Dash to Dock / Ubuntu Dock is not installed'
}

install_gnome_dock() {
    local schema=org.gnome.shell.extensions.dash-to-dock
    gset "$schema" dash-max-icon-size 32
    gset "$schema" extend-height false
    gset "$schema" dock-fixed false
    gset "$schema" autohide true
}

# --- Keyboard shortcuts ---

KEYBINDING_SCHEMA=org.gnome.settings-daemon.plugins.media-keys
KEYBINDING_BASE=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings

# add_shortcut <slug> <name> <command> <binding>
# Adds a custom shortcut without disturbing existing ones; does nothing when
# the key combination is already bound to a custom shortcut.
add_shortcut() {
    local slug=$1 name=$2 command=$3 binding=$4
    local path="$KEYBINDING_BASE/setup-$slug/" list existing
    list=$(gsettings get "$KEYBINDING_SCHEMA" custom-keybindings)

    for existing in $(grep -oE "/[^']+/" <<< "$list"); do
        [[ "$existing" == "$path" ]] && continue
        if [[ "$(gsettings get "$KEYBINDING_SCHEMA.custom-keybinding:$existing" binding)" == "'$binding'" ]]; then
            info "$binding is already bound; leaving it alone"
            return 0
        fi
    done

    local item="$KEYBINDING_SCHEMA.custom-keybinding:$path"
    gsettings set "$item" name "$name"
    gsettings set "$item" command "$command"
    gsettings set "$item" binding "$binding"

    if [[ "$list" != *"'$path'"* ]]; then
        if [[ "$list" == *"[]"* ]]; then
            list="['$path']"
        else
            list="${list%]}, '$path']"
        fi
        gsettings set "$KEYBINDING_SCHEMA" custom-keybindings "$list"
    fi
}

component gnome_shortcuts on 'Shortcuts: Super+I Settings, Super+E Files, Ctrl+Shift+Esc System Monitor'

advise_gnome_shortcuts() { need_gnome; }

install_gnome_shortcuts() {
    add_shortcut settings 'Open Settings' gnome-control-center '<Super>i'
    add_shortcut monitor 'Open System Monitor' gnome-system-monitor '<Primary><Shift>Escape'
    add_shortcut files 'Open Files' nautilus '<Super>e'
}

# --- Shell extensions ---
# https://github.com/essembeh/gnome-extensions-cli

component gnome_extensions on "GNOME Shell extensions (${#GNOME_EXTENSIONS[@]} from config.sh) and their settings"

advise_gnome_extensions() {
    need_gnome
    (( ${#GNOME_EXTENSIONS[@]} )) || unsupported 'GNOME_EXTENSIONS is empty in config.sh'
}

install_gnome_extensions() {
    local uuid dconf_file
    # gir1.2-gtop-2.0 is required by Vitals; Extension Manager gives a GUI.
    apt_install pipx dconf-cli gir1.2-gtop-2.0 gnome-shell-extension-manager
    pipx_install gnome-extensions-cli --system-site-packages

    for uuid in "${GNOME_EXTENSIONS[@]}"; do
        step "Extension $uuid"
        if gext install "$uuid"; then
            try gext enable "$uuid"
        else
            warn "could not install $uuid (it may not support GNOME $SYS_GNOME_VERSION yet)"
        fi
    done

    dconf_file=$(resolve_repo_path "$GNOME_EXTENSIONS_DCONF")
    if [[ -f "$dconf_file" ]]; then
        step 'Loading extension settings'
        dconf load /org/gnome/shell/extensions/ < "$dconf_file"
    else
        info "no extension settings file at $dconf_file; skipping"
    fi
    note 'GNOME Shell extensions become active after you log out and back in.'
}
