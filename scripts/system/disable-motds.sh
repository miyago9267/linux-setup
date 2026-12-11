#!/usr/bin/env bash
# 關閉預設的 MOTD 腳本。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

if [[ ! -d /etc/update-motd.d ]]; then
    log_yellow '/etc/update-motd.d not found, skipping'
    exit 0
fi
cd /etc/update-motd.d
chmod -x 10-help-text 50-landscape-sysinfo 50-motd-news 90-updates-available || true
