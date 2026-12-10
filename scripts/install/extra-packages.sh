#!/usr/bin/env bash
# 安裝編譯與監控用的額外套件（gcc、g++、colormake、perl、cron 等）。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

apt-get update
apt-get install -y \
    acl \
    colormake \
    cron \
    curl \
    g++ \
    gcc \
    htop \
    iftop \
    iotop \
    iputils-ping \
    lsof \
    nmap \
    net-tools \
    perl \
    screen \
    tar \
    tmux \
    unzip \
    vim \
    wget

apt-get autoremove -y --purge
apt-get autoclean
