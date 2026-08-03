#!/bin/bash
# Installs cloud provider CLIs: AWS CLI and Google Cloud SDK.

set +e

echo "=== Installing Cloud Environment Tools ==="

# --- AWS CLI ---

echo "--- Installing AWS CLI ---"
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
[ -f awscliv2.zip ] && rm -f awscliv2.zip
[ -d aws ] && rm -rf aws

# --- Google Cloud CLI ---
# source: https://cloud.google.com/sdk/docs/install#deb

echo "--- Installing Google Cloud CLI ---"
sudo apt-get install -y apt-transport-https ca-certificates gnupg curl
curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | sudo gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg
echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | sudo tee -a /etc/apt/sources.list.d/google-cloud-sdk.list
sudo apt-get update
sudo apt-get install -y google-cloud-cli

echo "dev_cloud_env.sh complete."