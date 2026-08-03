#!/bin/bash
# Configures user profile: GitHub avatar as profile picture, desktop wallpaper,
# GNOME appearance settings, dock behavior, and custom keyboard shortcuts.

set +e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== User Profile Setup ==="

# --- Profile Picture from GitHub ---

GITHUB_USER="AkshDesai04"
TEMP_PIC_PATH="/tmp/github_profile_pic.png"

echo "Fetching profile picture for '$GITHUB_USER'..."

AVATAR_URL=$(curl -s "https://api.github.com/users/$GITHUB_USER" | grep 'avatar_url' | cut -d '"' -f 4)

if [ -z "$AVATAR_URL" ]; then
    echo "WARNING: Could not fetch avatar URL for user '$GITHUB_USER'. Skipping profile picture."
else
    echo "Downloading profile picture..."
    curl -s -L "$AVATAR_URL" -o "$TEMP_PIC_PATH"

    if [ $? -ne 0 ]; then
        echo "WARNING: Failed to download profile picture. Skipping."
    else
        echo "Setting profile picture..."
        dbus-send --system --dest=org.freedesktop.Accounts \
            --type=method_call --print-reply \
            /org/freedesktop/Accounts/User$(id -u) \
            org.freedesktop.Accounts.User.SetIconFile \
            string:"$TEMP_PIC_PATH"

        if [ $? -ne 0 ]; then
            echo "WARNING: Failed to set profile picture via D-Bus. Copying to ~/.face as fallback."
            cp "$TEMP_PIC_PATH" "$HOME/.face"
        else
            echo "Profile picture set successfully."
        fi
    fi

    [ -f "$TEMP_PIC_PATH" ] && rm "$TEMP_PIC_PATH"
fi

# --- Desktop Wallpaper ---

WALLPAPER_PATH="$SCRIPT_DIR/wallpaper.jpg"

echo "--- Setting wallpaper ---"
if [ ! -f "$WALLPAPER_PATH" ]; then
    echo "WARNING: Wallpaper file not found at $WALLPAPER_PATH. Skipping."
else
    ABS_WALLPAPER_PATH=$(readlink -f "$WALLPAPER_PATH")
    WALLPAPER_URI="file://$ABS_WALLPAPER_PATH"

    gsettings set org.gnome.desktop.background picture-uri "$WALLPAPER_URI"
    gsettings set org.gnome.desktop.background picture-uri-dark "$WALLPAPER_URI"
    gsettings set org.gnome.desktop.background picture-options 'zoomed'
    echo "Wallpaper set to $WALLPAPER_URI"
fi

# --- GNOME Appearance and Dock Settings ---

echo "--- Configuring GNOME appearance ---"

gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface clock-show-seconds true
gsettings set org.gnome.desktop.interface clock-format '12h'
gsettings set org.gnome.desktop.interface accent-color 'teal'

echo "--- Configuring dock behavior ---"

gsettings set org.gnome.shell.extensions.dash-to-dock dash-max-icon-size 32
gsettings set org.gnome.shell.extensions.dash-to-dock extend-height false
gsettings set org.gnome.shell.extensions.dash-to-dock dock-fixed false
gsettings set org.gnome.shell.extensions.dash-to-dock autohide true

# --- Custom Keyboard Shortcuts ---

echo "--- Setting custom keyboard shortcuts ---"

gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings \
    "['/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/', \
      '/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/', \
      '/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2/']"

# Super+I → Settings
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ name 'Open Settings'
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ command 'gnome-control-center'
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0/ binding '<Super>i'

# Ctrl+Shift+Esc → System Monitor
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/ name 'Open System Monitor'
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/ command 'gnome-system-monitor'
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom1/ binding '<Primary><Shift>Escape'

# Super+E → Files
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2/ name 'Open Files'
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2/ command 'nautilus'
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom2/ binding '<Super>e'

echo "user_setup.sh complete."
