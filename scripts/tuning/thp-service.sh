#!/usr/bin/env bash
# 安裝並啟用 setup-thp systemd 服務（調整 THP 與 overcommit）。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

install -D -m 644 "${REPO_ROOT}/assets/etc/systemd/system/setup-thp.service" /etc/systemd/system/setup-thp.service
if have_systemd; then
    systemctl daemon-reload
    systemctl enable setup-thp.service
    systemctl start setup-thp.service
else
    log_yellow 'No systemd, skipping enabling setup-thp.service'
fi
