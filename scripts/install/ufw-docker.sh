#!/usr/bin/env bash
# 安裝 ufw-docker，讓 UFW 也能管 Docker 發佈的 port。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

# Install and setup ufw-docekr (https://github.com/chaifeng/ufw-docker#ufw-docker-%E5%B7%A5%E5%85%B7)

wget -O /usr/local/bin/ufw-docker https://github.com/chaifeng/ufw-docker/raw/master/ufw-docker
chmod +x /usr/local/bin/ufw-docker
ufw-docker install
systemctl restart ufw
ufw reload
