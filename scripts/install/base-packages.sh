#!/usr/bin/env bash
# 安裝基本套件並移除 open-vm-tools。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

apt-get update
apt-get install -y \
    acl \
    bash-completion \
    bsdmainutils \
    ca-certificates \
    curl \
    htop \
    iftop \
    iotop \
    iputils-ping \
    locales \
    lsd \
    lsof \
    net-tools \
    nmap \
    procps \
    rsync \
    screen \
    tar \
    tcpdump \
    tmux \
    tree \
    ufw \
    unzip \
    vim \
    wget \
    xz-utils

apt-get remove -y --auto-remove --purge open-vm-tools
