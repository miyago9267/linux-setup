#!/usr/bin/env bash
# 設定 sshd 的 port（參數或 SSH_PORT）；dnf、pacman 平台寫 sshd_config.d drop-in，SELinux 啟用時一併放行 port。

set -euo pipefail
# shellcheck source=../../lib/common.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/common.sh"
script_help "$@"
require_root
detect_os

SSH_PORT="${1:-${SSH_PORT:-}}"
ask_default SSH_PORT 'Please enter SSH port' '' valid_port

# SELinux 不放行非標準 port 會讓 sshd 起不來，所以先做，失敗就中止、不改 sshd 設定。
allow_selinux_port() {
    ((SSH_PORT != 22)) || return 0
    if ! { command -v selinuxenabled >/dev/null && selinuxenabled; }; then
        log_yellow 'SELinux is not enabled, skipping semanage'
        return 0
    fi
    command -v semanage >/dev/null || pkg_install policycoreutils-python-utils
    semanage port -a -t ssh_port_t -p tcp "${SSH_PORT}" 2>/dev/null ||
        semanage port -m -t ssh_port_t -p tcp "${SSH_PORT}" ||
        die "semanage could not allow tcp/${SSH_PORT} for sshd; sshd would fail to start"
}

dropin=/etc/ssh/sshd_config.d/00-linux-setup-port.conf
case "${PKG}" in
apt)
    sed -i -E "s/^Port .*/Port ${SSH_PORT}/" /etc/ssh/sshd_config
    ;;
dnf | pacman)
    allow_selinux_port
    install -d -m 755 /etc/ssh/sshd_config.d
    grep -qiE '^Include[[:space:]]+/etc/ssh/sshd_config\.d/' /etc/ssh/sshd_config ||
        sed -i '1i Include /etc/ssh/sshd_config.d/*.conf' /etc/ssh/sshd_config
    [[ ! -f "${dropin}" ]] || cp -p "${dropin}" "${dropin}.bak"
    printf 'Port %s\n' "${SSH_PORT}" >"${dropin}"
    if command -v sshd >/dev/null && ! sshd -t; then
        if [[ -f "${dropin}.bak" ]]; then mv -f "${dropin}.bak" "${dropin}"; else rm -f "${dropin}"; fi
        die 'sshd -t failed; drop-in reverted'
    fi
    rm -f "${dropin}.bak"
    ;;
esac
