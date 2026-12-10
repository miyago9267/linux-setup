#!/usr/bin/env bash
# 設定主機名稱（參數或 HOSTNAME_NEW，預設目前名稱）；沒有 systemd 時略過。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

HOSTNAME_NEW="${1:-${HOSTNAME_NEW:-}}"
ask_default HOSTNAME_NEW 'Please enter hostname' "$(hostname)" valid_hostname

if have_systemd; then
    hostnamectl set-hostname "${HOSTNAME_NEW}"
else
    log_yellow "No systemd, skipping hostname (${HOSTNAME_NEW})"
fi
