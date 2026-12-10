#!/usr/bin/env bash
# 安裝 NodeSource 的 Node.js 24 並安裝全域 npm 套件。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

apt-get update
curl -fsSL https://deb.nodesource.com/setup_24.x | bash -
apt-get update
apt-get install -y nodejs
"${REPO_ROOT}/assets/etc/cron.daily/upgrade-npm-packages"
