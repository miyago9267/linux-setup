#!/usr/bin/env bash
# 把 repo 放到主機上（/scripts/linux-setup）並執行 setup.sh，參數原樣轉給 setup.sh；可重跑，用法見 README.md。

set -euo pipefail

case "${1:-}" in
-h | --help)
    sed -n '2s/^# *//p' "${BASH_SOURCE[0]}"
    echo 'Usage: bootstrap.sh [--defaults | --select a,b,c | --list]，參數會轉給 setup.sh；setup.sh --help 看詳細說明。'
    exit 0
    ;;
esac

readonly REPO_URL="${REPO_URL:-https://github.com/miyago9267/linux-setup}"
readonly REPO_DIR="${REPO_DIR:-/scripts/linux-setup}"

if (($(id -u) != 0)); then
    echo 'Root is required; rerun with sudo.' >&2
    exit 1
fi

if command -v apt-get >/dev/null; then
    apt-get update
    apt-get install -y ca-certificates git
elif command -v dnf >/dev/null; then
    dnf -y install ca-certificates git findutils
elif command -v pacman >/dev/null; then
    pacman -Syu --noconfirm ca-certificates git
else
    echo 'Unsupported system: none of apt-get, dnf, pacman found.' >&2
    exit 1
fi

install -d -m 755 "$(dirname "${REPO_DIR}")"
if [[ -d "${REPO_DIR}/.git" ]]; then
    git -C "${REPO_DIR}" pull --ff-only
else
    git clone "${REPO_URL}" "${REPO_DIR}"
fi

cd "${REPO_DIR}"
find . -path ./.git -prune -o -type f -name '*.sh' -exec chmod +x {} +
exec ./setup.sh "$@"
