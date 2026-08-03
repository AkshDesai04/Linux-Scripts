#!/bin/bash
# Updates and upgrades all system packages to their latest versions.

set +e

echo "=== Updating and Upgrading System Packages ==="

echo "--- Updating package lists ---"
sudo apt-get update -y

echo "--- Upgrading installed packages ---"
sudo apt-get upgrade -y

echo "update_and_upgrade.sh complete."