#!/usr/bin/env bash
# 安裝 PHP 8.4 與常用擴充（ondrej PPA）並啟用 php-fpm。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

apt-get update
apt-get install -y apt-transport-https ca-certificates lsb-release software-properties-common
add-apt-repository -y ppa:ondrej/php
apt-get install -y php8.4 php8.4-{bcmath,bz2,cli,common,curl,fpm,gd,gmp,http,imagick,imap,mbstring,mongodb,mysql,pcov,pq,raphf,readline,redis,swoole,xml,yaml,zip,zstd}
systemctl enable php8.4-fpm
systemctl start php8.4-fpm
