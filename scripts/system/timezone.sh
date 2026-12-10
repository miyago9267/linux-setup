#!/usr/bin/env bash
# 設定時區（參數或 TIMEZONE，預設 Asia/Taipei）；沒有 systemd 時略過。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

TIMEZONE="${1:-${TIMEZONE:-}}"
ask_default TIMEZONE 'Please enter timezone' Asia/Taipei valid_timezone

if have_systemd; then
    timedatectl set-timezone "${TIMEZONE}"
else
    log_yellow "No systemd, skipping timezone (${TIMEZONE})"
fi
