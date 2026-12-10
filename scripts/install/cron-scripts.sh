#!/usr/bin/env bash
# 逐一詢問並安裝 assets/etc/cron.daily 的排程腳本。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

for file in "${REPO_ROOT}"/assets/etc/cron.daily/*; do
    filename=$(basename "${file}")
    read -r -p "Do you want to install ${filename}? (y/n) [y]: " choice
    choice=${choice:-y}
    case "${choice}" in
    [Yy]*)
        cp -f "${file}" /etc/cron.daily/
        chmod 700 "/etc/cron.daily/${filename}"
        chown root:root "/etc/cron.daily/${filename}"
        echo "${filename} installed"
        ;;
    [Nn]*)
        echo "${filename} not installed"
        ;;
    *)
        echo "Invalid choice. ${filename} not installed"
        ;;
    esac
done
