#!/bin/bash
# Installs programming languages, compilers, and their package managers.

set +e

echo "=== Installing Languages and Compilers ==="

echo "--- Installing build essentials and C/C++ toolchain ---"
sudo apt-get install -y build-essential gcc g++ make cmake clang automake

echo "--- Installing Python ---"
sudo apt-get install -y python3 python3-pip python3-venv

echo "--- Installing Java (OpenJDK) ---"
sudo apt-get install -y default-jdk

echo "--- Installing Go ---"
sudo apt-get install -y golang-go

echo "--- Installing Ruby ---"
sudo apt-get install -y ruby-full

echo "--- Installing PHP ---"
sudo apt-get install -y php

echo "--- Installing Rust and Cargo ---"
sudo apt-get install -y rustc cargo

echo "--- Installing Node.js and npm ---"
sudo apt-get install -y nodejs npm

echo "--- Installing CLI tools via pip and npm ---"
sudo apt-get install -y pipx
pipx install yq
sudo npm install -g fx

echo "dev_langs_comps.sh complete."