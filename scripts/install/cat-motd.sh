#!/usr/bin/env bash
# 安裝貓咪 MOTD 到 /etc/update-motd.d。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

install -D -m 700 "${REPO_ROOT}/assets/etc/update-motd.d/9999-cat" /etc/update-motd.d/9999-cat
