#!/bin/bash
# Enables and starts system services installed by earlier scripts.

set +e

echo "=== Enabling System Services ==="

echo "--- Enabling Redis ---"
sudo systemctl enable redis-server
sudo systemctl start redis-server

echo "--- Enabling SSH ---"
sudo systemctl enable ssh
sudo systemctl start ssh

echo "service_startup.sh complete."