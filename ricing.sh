#!/bin/bash
# Installs and configures GNOME Shell extensions for desktop customization.

set +e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Desktop Customization (Ricing) ==="

echo "--- Installing GNOME Shell extension installer ---"
wget -O gnome-shell-extension-installer \
    "https://github.com/brunelli/gnome-shell-extension-installer/raw/master/gnome-shell-extension-installer"
chmod +x gnome-shell-extension-installer

echo "--- Installing Vitals extension ---"
./gnome-shell-extension-installer 1460 --yes
gnome-extensions enable 'Vitals@CoreCoding.com'

echo "--- Configuring Vitals ---"
VITALS_SCHEMA="org.gnome.shell.extensions.vitals"
gsettings set $VITALS_SCHEMA show-cpu true
gsettings set $VITALS_SCHEMA show-memory true
gsettings set $VITALS_SCHEMA show-storage true
gsettings set $VITALS_SCHEMA show-temperature true
gsettings set $VITALS_SCHEMA show-disk true
gsettings set $VITALS_SCHEMA show-net true

echo "--- Loading extension manager configuration ---"
DCONF_FILE="$SCRIPT_DIR/gnome_extension_manager_config_export.dconf"
if [ -f "$DCONF_FILE" ]; then
    dconf load /org/gnome/shell/extensions/ < "$DCONF_FILE"
else
    echo "WARNING: dconf export file not found at $DCONF_FILE. Skipping."
fi

# Clean up the installer script
[ -f gnome-shell-extension-installer ] && rm -f gnome-shell-extension-installer

echo ""
echo "GNOME Shell extensions will take effect after your next login or reboot."
echo "ricing.sh complete."
