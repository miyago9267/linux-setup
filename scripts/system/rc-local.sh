#!/usr/bin/env bash
# 啟用 rc-local 並寫入開機時執行 ensure-ssh-host-keys.sh 的 rc.local。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root
detect_os

case "${PKG}" in
apt)
    rc_file=/etc/rc.local
    if have_systemd; then
        systemctl enable rc-local.service
    else
        log_yellow 'No systemd, skipping enabling rc-local.service'
    fi
    rm -rf /etc/rc.local
    ;;
dnf)
    # rc-local.service 由 systemd generator 在 /etc/rc.d/rc.local 可執行時自動產生，不用 enable。
    rc_file=/etc/rc.d/rc.local
    install -d -m 755 /etc/rc.d
    ln -sfn rc.d/rc.local /etc/rc.local
    ;;
pacman)
    # Arch 沒有 rc-local.service，自備一個。
    rc_file=/etc/rc.local
    cat >/etc/systemd/system/rc-local.service <<'UNIT'
[Unit]
Description=/etc/rc.local Compatibility
ConditionFileIsExecutable=/etc/rc.local
After=network.target

[Service]
Type=oneshot
ExecStart=/etc/rc.local
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
UNIT
    if have_systemd; then
        systemctl daemon-reload
        systemctl enable rc-local.service
    else
        log_yellow 'No systemd, skipping enabling rc-local.service'
    fi
    ;;
esac

cat >"${rc_file}" <<'RC'
#!/bin/bash

/scripts/ensure-ssh-host-keys.sh

exit 0
RC
chmod 700 "${rc_file}"
