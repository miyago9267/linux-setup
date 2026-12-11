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

# 設定 OS_ID、OS_VERSION_ID、OS_LIKE（ID_LIKE）與 PKG（apt、dnf 或 pacman，依 ID/ID_LIKE 判斷）。
detect_os() {
    [[ -f /etc/os-release ]] || die '/etc/os-release not found'
    OS_ID="$(. /etc/os-release && echo "${ID}")"
    OS_VERSION_ID="$(. /etc/os-release && echo "${VERSION_ID:-}")"
    OS_LIKE="$(. /etc/os-release && echo "${ID_LIKE:-}")"
    PKG=''
    local id
    for id in "${OS_ID}" ${OS_LIKE}; do
        case "${id}" in
        debian | ubuntu) PKG=apt ;;
        rhel | fedora | centos | amzn) PKG=dnf ;;
        arch) PKG=pacman ;;
        esac
        [[ -z "${PKG}" ]] || break
    done
    [[ -n "${PKG}" ]] || die "Unsupported OS: ${OS_ID} (${OS_LIKE:-no ID_LIKE})"
    command -v "${PKG/apt/apt-get}" >/dev/null || die "${OS_ID} ${OS_VERSION_ID} has no ${PKG}; unsupported"
    export OS_ID OS_VERSION_ID OS_LIKE PKG
}

# platform_supported TAG...：目前的 PKG 在標籤清單內就成功。
platform_supported() {
    local tag
    for tag in "$@"; do
        [[ "${tag}" == "${PKG:-}" ]] && return 0
    done
    return 1
}

pkg_update() {
    case "${PKG}" in
    apt) apt-get update ;;
    dnf) dnf -y makecache ;;
    pacman) pacman -Syu --noconfirm ;; # Arch 不支援部分升級，所以更新索引時一併升級
    esac
}

pkg_install() {
    case "${PKG}" in
    apt) apt-get install -y "$@" ;;
    dnf) dnf -y install "$@" ;;
    pacman) pacman -S --needed --noconfirm "$@" ;;
    esac
}

# pkg_remove PKG...：沒裝的套件直接略過。
pkg_remove() {
    local p
    for p; do
        case "${PKG}" in
        apt) apt-get remove -y --auto-remove --purge "${p}" ;;
        dnf) ! rpm -q "${p}" >/dev/null 2>&1 || dnf -y remove "${p}" ;;
        pacman) ! pacman -Qq "${p}" >/dev/null 2>&1 || pacman -Rns --noconfirm "${p}" ;;
        esac
    done
}

# pkg_install_optional PKG...：dnf、pacman 上找不到的套件略過並列出，其餘照裝；apt 同 pkg_install。
pkg_install_optional() {
    [[ "${PKG}" != apt ]] || { pkg_install "$@"; return; }
    local p todo=() missing=() rc=0
    for p; do
        case "${PKG}" in
        dnf) rpm -q --whatprovides "${p}" >/dev/null 2>&1 && continue ;;
        pacman) if pacman -Si "${p}" >/dev/null 2>&1; then todo+=("${p}"); else missing+=("${p}"); fi; continue ;;
        esac
        todo+=("${p}")
    done
    if ((${#todo[@]})); then
        if [[ "${PKG}" == dnf ]]; then
            dnf -y install --setopt=strict=0 "${todo[@]}" || rc=$?
            for p in "${todo[@]}"; do
                rpm -q --whatprovides "${p}" >/dev/null 2>&1 || missing+=("${p}")
            done
        else
            pkg_install "${todo[@]}" || rc=$?
        fi
    fi
    ((${#missing[@]} == 0)) || log_yellow "略過（${OS_ID} 套件庫找不到）：${missing[*]}"
    return "${rc}"
}

# 只有 Rocky/Alma/CentOS/RHEL 有 EPEL；Amazon Linux 與 Fedora 不需要，apt 不適用。
pkg_enable_epel() {
    [[ "${PKG}" == dnf ]] || return 0
    case "${OS_ID}" in
    rocky | almalinux | centos) pkg_install epel-release ;;
    rhel) pkg_install "https://dl.fedoraproject.org/pub/epel/epel-release-latest-${OS_VERSION_ID%%.*}.noarch.rpm" ;;
    esac
}

# 印出 amd64 或 arm64，其他架構報錯。
cpu_arch() {
    case "$(uname -m)" in
    x86_64) echo amd64 ;;
    aarch64 | arm64) echo arm64 ;;
    *) die "Unsupported architecture: $(uname -m)" ;;
    esac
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

# sync_files DIR/ [SRC]：把 SRC（預設 files）下的 DIR/ 複製到 DIR/，並保留目的目錄原本的權限；來源沒有該目錄就略過。
sync_files() {
    local dest="$1" src="${REPO_ROOT}/${2:-files}" mode
    [[ -d "${src}${dest}" ]] || return 0
    mkdir -p "${dest}"
    mode="$(stat -c '%a' "${dest}")"
    rsync -a --chown=root:root "${src}${dest}" "${dest}"
    chmod "${mode}" "${dest}"
}
