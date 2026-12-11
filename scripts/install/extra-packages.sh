#!/usr/bin/env bash
# 安裝編譯與監控用的額外套件（gcc、g++、colormake、perl、cron 等；dnf 平台找不到的會略過並列出）。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root
detect_os

pkg_update
case "${PKG}" in
apt)
    pkg_install \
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
    ;;
dnf)
    pkg_enable_epel
    pkg_install_optional \
        acl \
        colormake \
        cronie \
        curl \
        gcc \
        gcc-c++ \
        htop \
        iftop \
        iotop \
        iputils \
        lsof \
        nmap \
        net-tools \
        perl \
        screen \
        tar \
        tmux \
        unzip \
        vim-enhanced \
        wget
    ;;
pacman)
    pkg_install_optional \
        acl \
        colormake \
        cronie \
        curl \
        gcc \
        htop \
        iftop \
        iotop \
        iputils \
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
    ;;
esac
