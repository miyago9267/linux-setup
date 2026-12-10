#!/usr/bin/env bash
# 把 files/ 的 etc、root、scripts 同步到系統（/etc、/root、/scripts）。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

# 同步會把 sshd_config 還原成 Port 占位符，先記下目前的 port 再套回去。
current_port="$(sed -nE 's/^Port ([0-9]+)$/\1/p' /etc/ssh/sshd_config 2>/dev/null | head -n1 || true)"

for dir in /etc/ /root/ /scripts/; do
    log_green "Syncing ${dir}"
    sync_files "${dir}"
done

if [[ -n "${current_port}" ]]; then
    sed -i -E "s/^Port .*/Port ${current_port}/" /etc/ssh/sshd_config
fi
