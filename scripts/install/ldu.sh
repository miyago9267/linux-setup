#!/usr/bin/env bash
# 安裝 ldu（依大小排序的 du）到 /usr/local/bin。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

cat >/usr/local/bin/ldu <<'SCRIPT'
#!/bin/sh

if [ $# -eq 0 ]; then
    du -had1 . | sort -h | column -t
else
    du -had1 "$@" | sort -h | column -t
fi
SCRIPT
chmod +x /usr/local/bin/ldu
