#!/usr/bin/env bash
# 安裝 Node.js（apt、dnf 用 NodeSource 24，pacman 用官方套件） 並安裝全域 npm 套件。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root
detect_os

pkg_update
case "${PKG}" in
apt) curl -fsSL https://deb.nodesource.com/setup_24.x | bash - ;;
dnf) curl -fsSL https://rpm.nodesource.com/setup_24.x | bash - ;;
esac
case "${PKG}" in
pacman) pkg_install nodejs npm corepack ;;
*)
    pkg_update
    pkg_install nodejs
    ;;
esac
"${REPO_ROOT}/assets/etc/cron.daily/upgrade-npm-packages"
