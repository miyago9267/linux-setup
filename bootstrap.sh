#!/usr/bin/env bash
# 把 repo 放到主機上（/scripts/linux-setup）並執行 setup.sh；可重跑，用法見 README.md。

set -euo pipefail

if [[ "${1:-}" == -h || "${1:-}" == --help ]]; then
    sed -n '2s/^# *//p' "${BASH_SOURCE[0]}"
    exit 0
fi

readonly REPO_URL="${REPO_URL:-https://github.com/miyago9267/linux-setup}"
readonly REPO_DIR="${REPO_DIR:-/scripts/linux-setup}"

if (($(id -u) != 0)); then
    echo 'Root is required; rerun with sudo.' >&2
    exit 1
fi

apt-get update
apt-get install -y ca-certificates git

install -d -m 755 "$(dirname "${REPO_DIR}")"
if [[ -d "${REPO_DIR}/.git" ]]; then
    git -C "${REPO_DIR}" pull --ff-only
else
    git clone "${REPO_URL}" "${REPO_DIR}"
fi

cd "${REPO_DIR}"
find . -path ./.git -prune -o -type f -name '*.sh' -exec chmod +x {} +
exec ./setup.sh
