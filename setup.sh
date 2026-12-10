#!/usr/bin/env bash
# 設定新的 Ubuntu 24.04 主機（可重跑）：先問完 SSH port、時區、主機名稱，再依序執行各步驟腳本。

set -euo pipefail

cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
# shellcheck source=lib/common.sh
source lib/common.sh
script_help "$@"
require_root
detect_os

case "${OS_ID}-${OS_VERSION_ID}" in
ubuntu-24.04) ;;
*) die "Unsupported OS: ${OS_ID} ${OS_VERSION_ID} (only Ubuntu 24.04 is supported)" ;;
esac

# 問題一次問完；已設環境變數 SSH_PORT、TIMEZONE、HOSTNAME_NEW 的就跳過。
ask_default SSH_PORT 'Please enter SSH port' '' valid_port
ask_default TIMEZONE 'Please enter timezone' Asia/Taipei valid_timezone
ask_default HOSTNAME_NEW 'Please enter hostname' "$(hostname)" valid_hostname
export SSH_PORT TIMEZONE HOSTNAME_NEW

steps=(
    scripts/install/base-packages.sh
    scripts/system/install-files.sh
    scripts/security/ssh-port.sh
    scripts/install/ldu.sh
    scripts/security/ufw.sh
    scripts/system/locale.sh
    scripts/system/timezone.sh
    scripts/system/hostname.sh
    scripts/install/shfmt.sh
    scripts/system/rc-local.sh
    scripts/install/7zip.sh
    scripts/install/cat-motd.sh
    scripts/tuning/disable-ipv6.sh
    scripts/system/disable-motds.sh
    scripts/tuning/thp-service.sh
)

for step in "${steps[@]}"; do
    log_green "==> ${step}"
    "./${step}"
done

log_green 'Done, make sure to reboot!'
