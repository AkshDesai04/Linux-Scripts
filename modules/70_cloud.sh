#!/usr/bin/env bash
# Cloud provider command-line tools.

category cloud 'Cloud CLIs'

# --- AWS CLI v2 ---
# https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html

component awscli on 'AWS CLI v2'

advise_awscli() { need_arch amd64 arm64; }

installed_awscli() { have aws; }

install_awscli() {
    local arch=x86_64 dir
    [[ "$SYS_ARCH" == arm64 ]] && arch=aarch64
    have unzip || apt_install unzip
    dir=$(make_tmpdir)
    download "https://awscli.amazonaws.com/awscli-exe-linux-$arch.zip" "$dir/awscliv2.zip"
    unzip -q "$dir/awscliv2.zip" -d "$dir"
    # --update makes this safe when an older v2 is already present.
    sudo "$dir/aws/install" --update
    rm -rf "$dir"
}

# --- Google Cloud CLI ---
# https://cloud.google.com/sdk/docs/install#deb

component gcloud on 'Google Cloud CLI (gcloud)'

installed_gcloud() { pkg_installed google-cloud-cli; }

install_gcloud() {
    apt_add_repo google-cloud-sdk https://packages.cloud.google.com/apt/doc/apt-key.gpg \
        'https://packages.cloud.google.com/apt cloud-sdk main'
    apt_install google-cloud-cli
}
