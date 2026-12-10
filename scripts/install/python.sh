#!/usr/bin/env bash
# 安裝 Python 3.12（deadsnakes PPA）並更新 pip。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root

add-apt-repository ppa:deadsnakes/ppa -y
apt-get update
apt-get install -y python3.12 libpython3.12-dev
cd /tmp
curl -sSL https://bootstrap.pypa.io/get-pip.py -o get-pip.py
python3.12 get-pip.py
rm -rf get-pip.py
apt-get reinstall -y python3-pip
python3.12 -m pip install --upgrade --no-cache-dir pip setuptools wheel
python3.12 -m pip cache purge
python3 -m pip install --upgrade --no-cache-dir pip setuptools wheel
python3 -m pip cache purge
apt-get reinstall -y python3-requests python3-urllib3
