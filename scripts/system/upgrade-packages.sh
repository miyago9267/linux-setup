#!/usr/bin/env bash
# 更新並升級 apt 套件，清理不需要的套件。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

apt-get update
apt-get upgrade
apt-get autoremove --purge
apt-get autoclean
