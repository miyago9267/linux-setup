#!/usr/bin/env bash
# 把 files/（共用）與 files-apt/（只給 apt 平台）的 etc、root、scripts 同步到系統（/etc、/root、/scripts）。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

detect_os

# files-apt/ 是 Ubuntu/Debian 版的 profile、bash.bashrc、sshd_config 等，dnf 平台不能覆蓋；
# 同步會把 sshd_config 還原成 Port 占位符，先記下目前的 port 再套回去。
current_port=''
if [[ "${PKG}" == apt ]]; then
    current_port="$(sed -nE 's/^Port ([0-9]+)$/\1/p' /etc/ssh/sshd_config 2>/dev/null | head -n1 || true)"
fi

for dir in /etc/ /root/ /scripts/; do
    log_green "Syncing ${dir}"
    sync_files "${dir}"
    if [[ "${PKG}" == apt ]]; then sync_files "${dir}" files-apt; fi
done

if [[ -n "${current_port}" ]]; then
    sed -i -E "s/^Port .*/Port ${current_port}/" /etc/ssh/sshd_config
fi
