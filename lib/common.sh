#!/usr/bin/env bash
# 共用函式：log、root 檢查、OS 偵測、提問與驗證、檔案同步。由其他腳本 source，不單獨執行。

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." &>/dev/null && pwd)"
export REPO_ROOT

log_green() { echo -e "\033[32m$*\033[0m"; }
log_yellow() { echo -e "\033[33m$*\033[0m" >&2; }
log_red() { echo -e "\033[31m$*\033[0m" >&2; }

die() {
    log_red "$*"
    exit 1
}

require_root() {
    ((EUID == 0)) || die 'Root is required; rerun with sudo.'
}

# 呼叫端腳本的第 2 行註解即用途；-h/--help 時印出並結束。
script_help() {
    case "${1:-}" in
    -h | --help)
        sed -n '2s/^# *//p' "${BASH_SOURCE[1]}"
        exit 0
        ;;
    esac
}

# 設定 OS_ID（debian/ubuntu）與 OS_VERSION_ID。
detect_os() {
    [[ -f /etc/os-release ]] || die '/etc/os-release not found'
    OS_ID="$(. /etc/os-release && echo "${ID}")"
    OS_VERSION_ID="$(. /etc/os-release && echo "${VERSION_ID}")"
    case "${OS_ID}" in
    debian | ubuntu) ;;
    *) die "Unsupported OS: ${OS_ID}" ;;
    esac
    export OS_ID OS_VERSION_ID
}

have_systemd() {
    [[ -d /run/systemd/system ]]
}

has_tty() {
    { : </dev/tty; } 2>/dev/null
}

# ask_default VAR PROMPT [DEFAULT] [VALIDATOR]：VAR 已有值就只驗證；否則從 /dev/tty 詢問，沒有 tty 就報錯。
ask_default() {
    local var="$1" prompt="$2" default="${3:-}" check="${4:-}" answer
    if [[ -n "${!var:-}" ]]; then
        [[ -z "${check}" ]] || "${check}" "${!var}" || die "Invalid ${var}: ${!var}"
        return 0
    fi
    has_tty || die "${var} is not set and there is no tty to ask; set the ${var} environment variable."
    while true; do
        read -r -p "${prompt}${default:+ [${default}]}: " answer </dev/tty
        answer="${answer:-${default}}"
        if [[ -n "${answer}" ]] && { [[ -z "${check}" ]] || "${check}" "${answer}"; }; then
            break
        fi
        log_red "Invalid value: ${answer}"
    done
    printf -v "${var}" '%s' "${answer}"
}

valid_port() {
    if ! [[ "$1" =~ ^[0-9]+$ ]] || (($1 < 1 || $1 > 65535)); then
        log_red 'Port must be a number between 1 and 65535'
        return 1
    fi
    # 已被 sshd 以外的程式佔用時拒絕；沒有 ss 就略過檢查。
    if command -v ss >/dev/null && ss -H -tulnp "sport = :$1" | grep -qv '"sshd"'; then
        log_red "Port $1 is already in use"
        return 1
    fi
}

valid_timezone() {
    [[ "$1" =~ ^[A-Za-z0-9_+/-]+$ ]] || return 1
    have_systemd || return 0
    timedatectl list-timezones | grep -qx "$1"
}

valid_hostname() {
    [[ "$1" =~ ^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?$ ]] || {
        log_red 'Hostname may only contain letters, digits and hyphens (max 63 chars)'
        return 1
    }
}

# sync_files DIR/：把 files/DIR/ 複製到 DIR/，並保留目的目錄原本的權限。
sync_files() {
    local dest="$1" mode
    mkdir -p "${dest}"
    mode="$(stat -c '%a' "${dest}")"
    rsync -a --chown=root:root "${REPO_ROOT}/files${dest}" "${dest}"
    chmod "${mode}" "${dest}"
}
