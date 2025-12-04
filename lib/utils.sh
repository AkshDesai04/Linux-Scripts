#!/bin/bash

# Utility functions for logging and package installation

log() {
  echo "--- $1 ---"
}

install_packages() {
  log "Installing $1"
  shift
  sudo apt install -y "$@"
}
