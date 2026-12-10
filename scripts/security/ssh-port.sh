#!/usr/bin/env bash
# 設定 sshd 的 port（參數或 SSH_PORT）。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

SSH_PORT="${1:-${SSH_PORT:-}}"
ask_default SSH_PORT 'Please enter SSH port' '' valid_port

sed -i -E "s/^Port .*/Port ${SSH_PORT}/" /etc/ssh/sshd_config
