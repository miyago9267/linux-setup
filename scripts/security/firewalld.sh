#!/usr/bin/env bash
# 在 firewalld 放行 SSH port（不啟用 firewalld、不安裝）；沒有 firewall-cmd 就略過。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

SSH_PORT="${1:-${SSH_PORT:-}}"
ask_default SSH_PORT 'Please enter SSH port' '' valid_port

if ! command -v firewall-cmd >/dev/null; then
    log_yellow 'firewall-cmd not found, skipping'
    exit 0
fi

if firewall-cmd --state >/dev/null 2>&1; then
    firewall-cmd --permanent --add-port="${SSH_PORT}/tcp"
    firewall-cmd --reload
else
    firewall-offline-cmd --add-port="${SSH_PORT}/tcp"
fi
