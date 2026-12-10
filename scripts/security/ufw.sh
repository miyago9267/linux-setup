#!/usr/bin/env bash
# 關閉 UFW 的 IPv6 並放行 SSH port（不啟用 UFW）。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

SSH_PORT="${1:-${SSH_PORT:-}}"
ask_default SSH_PORT 'Please enter SSH port' '' valid_port

sed -i 's/^IPV6=yes/IPV6=no/' /etc/default/ufw
ufw allow "${SSH_PORT}"/tcp comment ssh
