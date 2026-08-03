#!/bin/bash
# Sets up the development environment: Docker, Redis, PostgreSQL, MySQL,
# Ollama, Postman, and other development infrastructure.

set +e

echo "=== Setting Up Development Environment ==="

# --- Docker ---

echo "--- Installing Docker ---"
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker $USER
echo "NOTE: Log out and back in for Docker group changes to take effect."

# --- Redis ---

echo "--- Installing Redis ---"
sudo apt-get install -y lsb-release curl gpg
curl -fsSL https://packages.redis.io/gpg | sudo gpg --dearmor -o /usr/share/keyrings/redis-archive-keyring.gpg
sudo chmod 644 /usr/share/keyrings/redis-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/redis-archive-keyring.gpg] https://packages.redis.io/deb $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/redis.list
sudo apt-get update
sudo apt-get install -y redis

# --- Postman ---

echo "--- Installing Postman ---"
sudo snap install postman

# --- Ollama ---

echo "--- Installing Ollama ---"
curl -fsSL https://ollama.com/install.sh | sh

# --- MySQL ---

echo "--- Installing MySQL Server ---"
sudo apt-get install -y mysql-server

# --- PostgreSQL and pgAdmin ---

echo "--- Installing PostgreSQL and pgAdmin ---"
sudo apt-get install -y postgresql postgresql-contrib
# source: https://www.pgadmin.org/download/pgadmin-4-apt/
curl -fsS https://www.pgadmin.org/static/packages_pgadmin_org.pub | sudo gpg --dearmor -o /etc/apt/keyrings/packages-pgadmin-org.gpg
sudo sh -c 'echo "deb [signed-by=/etc/apt/keyrings/packages-pgadmin-org.gpg] https://ftp.postgresql.org/pub/pgadmin/pgadmin4/apt/$(lsb_release -cs) pgadmin4 main" > /etc/apt/sources.list.d/pgadmin4.list'
sudo apt-get update
sudo apt-get install -y pgadmin4

# --- Multimedia and Virtualization ---

echo "--- Installing Wine ---"
sudo apt-get install -y wine64

echo "--- Installing FFmpeg ---"
sudo apt-get install -y ffmpeg

echo "--- Installing VirtualBox ---"
sudo apt-get install -y virtualbox

echo "dev_env.sh complete."