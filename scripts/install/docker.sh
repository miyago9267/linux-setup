#!/usr/bin/env bash
# 安裝 Docker Engine 並啟用服務（apt/rhel 系用官方套件庫，Amazon Linux 用內建 docker 套件）。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root
detect_os

case "${PKG}" in
apt)
    pkg_update
    if [ "${OS_ID}" = 'debian' ]; then
        pkg_remove docker.io docker-doc docker-compose podman-docker containerd runc
    else
        pkg_remove docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc
    fi

    pkg_install ca-certificates curl
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL "https://download.docker.com/linux/${OS_ID}/gpg" -o /etc/apt/keyrings/docker.asc
    chmod a+r /etc/apt/keyrings/docker.asc
    echo \
        "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/${OS_ID} $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" |
        tee /etc/apt/sources.list.d/docker.list >/dev/null

    pkg_update
    pkg_install \
        containerd.io \
        docker-ce \
        docker-ce-cli \
        docker-compose-plugin \
        docker-buildx-plugin
    ;;
dnf)
    if [[ "${OS_ID}" == amzn ]]; then
        pkg_install docker
    else
        # 官方 repo 只有 rhel、centos、fedora 三種；Rocky/Alma 用 centos。
        repo=centos
        case "${OS_ID}" in
        rhel | fedora) repo="${OS_ID}" ;;
        esac
        pkg_remove docker docker-client docker-client-latest docker-common docker-latest \
            docker-latest-logrotate docker-logrotate docker-engine podman runc
        pkg_install_optional ca-certificates curl
        curl -fsSL "https://download.docker.com/linux/${repo}/docker-ce.repo" -o /etc/yum.repos.d/docker-ce.repo
        pkg_install \
            containerd.io \
            docker-ce \
            docker-ce-cli \
            docker-compose-plugin \
            docker-buildx-plugin
    fi
    ;;
pacman)
    pkg_update
    pkg_install docker docker-compose docker-buildx
    ;;
esac

if have_systemd; then
    systemctl enable docker
    systemctl start docker
else
    log_yellow 'No systemd, skipping enabling docker.service'
fi
