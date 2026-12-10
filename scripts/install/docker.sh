#!/usr/bin/env bash
# 安裝 Docker Engine（官方 apt 套件庫）並啟用服務。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

detect_os

apt-get update

if [ "${OS_ID}" = 'debian' ]; then
    for package in docker.io docker-doc docker-compose podman-docker containerd runc; do
        apt-get remove -y --auto-remove --purge "${package}"
    done
elif [ "${OS_ID}" = 'ubuntu' ]; then
    for package in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do
        apt-get remove -y --auto-remove --purge "${package}"
    done
fi

apt-get install -y ca-certificates curl
install -m 0755 -d /etc/apt/keyrings
curl -fsSL "https://download.docker.com/linux/${OS_ID}/gpg" -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
echo \
    "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/${OS_ID} $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" |
    tee /etc/apt/sources.list.d/docker.list >/dev/null

apt-get update
apt-get install -y \
    containerd.io \
    docker-ce \
    docker-ce-cli \
    docker-compose-plugin \
    docker-buildx-plugin

systemctl enable docker
systemctl start docker
