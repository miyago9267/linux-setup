#!/usr/bin/env bash
# 安裝 7-Zip（7zz、7zzs）到 /opt/7zip 並連結到 /usr/local/bin。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

case "$(dpkg --print-architecture)" in
amd64) ARCH='x64' ;;
arm64) ARCH='arm64' ;;
*) die "Unsupported architecture: $(dpkg --print-architecture)" ;;
esac
FILE_NAME="7z2501-linux-${ARCH}.tar.xz"

# Run
rm -rf /opt/7zip
mkdir -p /opt/7zip
cd /opt/7zip
wget "https://www.7-zip.org/a/${FILE_NAME}"
tar -xvf "${FILE_NAME}"
rm "${FILE_NAME}"
rm -rf /usr/local/bin/7zz /usr/local/bin/7zzs
ln -s /opt/7zip/7zz /usr/local/bin/7zz
ln -s /opt/7zip/7zzs /usr/local/bin/7zzs
