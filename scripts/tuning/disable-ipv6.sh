#!/usr/bin/env bash
# 用 sysctl 關閉 IPv6。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

install -D -m 644 "${REPO_ROOT}/assets/etc/sysctl.d/disable-ipv6.conf" /etc/sysctl.d/disable-ipv6.conf
sysctl --system || log_yellow 'sysctl --system reported errors (read-only /proc/sys in containers?)'
