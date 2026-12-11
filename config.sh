#!/usr/bin/env bash
# Personal settings. Edit these (or export the variables before running
# main.sh) to adapt the setup to your own account.

# GitHub account whose avatar becomes the login profile picture.
# Leave empty to disable the profile_picture component.
GITHUB_USER="${GITHUB_USER-AkshDesai04}"

# Wallpaper image; relative paths are resolved against the repository root.
WALLPAPER_FILE="${WALLPAPER_FILE:-wallpaper.jpg}"

# GNOME Shell extensions to install, by UUID (see extensions.gnome.org).
GNOME_EXTENSIONS=(
    'Vitals@CoreCoding.com'
    'blur-my-shell@aunetx'
    'clipboard-indicator@tudmotu.com'
)

# dconf dump loaded into /org/gnome/shell/extensions/ after the extensions
# are installed. Export your own with:
#   dconf dump /org/gnome/shell/extensions/ > gnome_extension_manager_config_export.dconf
GNOME_EXTENSIONS_DCONF="${GNOME_EXTENSIONS_DCONF:-gnome_extension_manager_config_export.dconf}"
