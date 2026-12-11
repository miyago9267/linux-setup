#!/usr/bin/env bash
# 更新並升級套件（apt、dnf 或 pacman），清理不需要的套件。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root
detect_os

case "${PKG}" in
apt)
    apt-get update
    apt-get upgrade
    apt-get autoremove --purge
    apt-get autoclean
    ;;
dnf)
    dnf upgrade
    dnf autoremove
    dnf clean packages
    ;;
pacman)
    pacman -Syu
    ;;
esac
