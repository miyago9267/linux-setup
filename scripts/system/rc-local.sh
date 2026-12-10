#!/usr/bin/env bash
# 啟用 rc-local 並寫入開機時執行 ensure-ssh-host-keys.sh 的 /etc/rc.local。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

if have_systemd; then
    systemctl enable rc-local.service
else
    log_yellow 'No systemd, skipping enabling rc-local.service'
fi

rm -rf /etc/rc.local
cat >/etc/rc.local <<'RC'
#!/bin/bash

/scripts/ensure-ssh-host-keys.sh

exit 0
RC
chmod 700 /etc/rc.local
