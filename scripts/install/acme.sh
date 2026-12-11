#!/usr/bin/env bash
# 安裝 acme.sh，預設 CA 設為 Let's Encrypt 並開啟自動更新。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

ask_default EMAIL '請輸入email'

detect_os
pkg_update
case "${PKG}" in
apt) pkg_install cron git ;;
dnf)
    pkg_install cronie git
    if have_systemd; then systemctl enable --now crond; fi
    ;;
pacman)
    pkg_install cronie git
    if have_systemd; then systemctl enable --now cronie; fi
    ;;
esac

cd /tmp
git clone https://github.com/acmesh-official/acme.sh.git
cd ./acme.sh
./acme.sh --install -m "${EMAIL}"
~/.acme.sh/acme.sh --set-default-ca --server letsencrypt
~/.acme.sh/acme.sh --upgrade --auto-upgrade
cd /tmp
rm -rf ./acme.sh
