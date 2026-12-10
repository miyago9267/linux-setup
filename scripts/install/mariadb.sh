#!/usr/bin/env bash
# 安裝 MariaDB 11.7.2（官方套件庫）並啟用服務。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

cd /tmp/
curl -LsS -O https://downloads.mariadb.com/MariaDB/mariadb_repo_setup
bash mariadb_repo_setup --mariadb-server-version=11.7.2
rm -rf /etc/apt/sources.list.d/mariadb.list.*
apt-get install -y mariadb-server
systemctl enable mariadb
systemctl start mariadb
rm mariadb_repo_setup
