#!/usr/bin/env bash
# 依 CPU 架構下載並安裝 shfmt 到 /usr/local/bin。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

SHFMT_VERSION='v3.12.0'
ARCH="$(dpkg --print-architecture)"
case "${ARCH}" in
amd64 | arm64) ;;
*) die "Unsupported architecture: ${ARCH}" ;;
esac

curl -fL "https://github.com/mvdan/sh/releases/download/${SHFMT_VERSION}/shfmt_${SHFMT_VERSION}_linux_${ARCH}" -o /usr/local/bin/shfmt
chmod +x /usr/local/bin/shfmt
