#!/usr/bin/env bash
# 安裝基本套件並移除 open-vm-tools（dnf 平台找不到的套件會略過並列出）。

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
    ;;
dnf)
    pkg_enable_epel
    pkg_install_optional \
        acl \
        bash-completion \
        ca-certificates \
        curl \
        htop \
        iftop \
        iotop \
        iputils \
        lsd \
        lsof \
        net-tools \
        nmap \
        procps-ng \
        rsync \
        screen \
        tar \
        tcpdump \
        tmux \
        tree \
        unzip \
        util-linux \
        vim-enhanced \
        wget \
        xz
    ;;
pacman)
    pkg_install_optional \
        acl \
        bash-completion \
        ca-certificates \
        curl \
        htop \
        iftop \
        iotop \
        iputils \
        lsd \
        lsof \
        net-tools \
        nmap \
        procps-ng \
        rsync \
        screen \
        tar \
        tcpdump \
        tmux \
        tree \
        ufw \
        unzip \
        util-linux \
        vim \
        wget \
        xz
    ;;
esac

pkg_remove open-vm-tools
