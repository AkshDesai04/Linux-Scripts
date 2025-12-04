#!/bin/bash

set +e

source "$(dirname "${BASH_SOURCE[0]}")/../lib/utils.sh"

log "Updating package lists"
sudo apt update -y

log "Upgrading packages"
sudo apt upgrade -y
