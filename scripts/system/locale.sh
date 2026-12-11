#!/usr/bin/env bash
# 設定 en_US.UTF-8 locale（apt 與 pacman 用 locale-gen，dnf 用 glibc-langpack-en）。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root
detect_os

case "${PKG}" in
apt)
    sed -i 's/^# *\(en_US\.UTF-8 UTF-8\)/\1/' /etc/locale.gen
    locale-gen en_US.UTF-8
    update-locale LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
    ;;
dnf)
    pkg_install glibc-langpack-en
    if have_systemd; then
        localectl set-locale LANG=en_US.UTF-8
    else
        echo 'LANG=en_US.UTF-8' >/etc/locale.conf
    fi
    ;;
pacman)
    sed -i 's/^#\(en_US\.UTF-8 UTF-8\)/\1/' /etc/locale.gen
    locale-gen
    echo 'LANG=en_US.UTF-8' >/etc/locale.conf
    ;;
esac
