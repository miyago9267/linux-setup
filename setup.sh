#!/usr/bin/env bash
# 設定新的 Ubuntu / Debian / RHEL 系（dnf）/ Arch（pacman）主機（可重跑）：用選單勾選步驟，先問完被選步驟需要的問題，再依序執行。

set -euo pipefail

cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
# shellcheck source=lib/common.sh
source lib/common.sh
# shellcheck source=lib/menu.sh
source lib/menu.sh

# 腳本|名稱|分類|預設勾選|平台（apt、dnf，空白分隔）；順序即執行順序
# （install-files 要在 ssh-port 之前，否則 apt 平台的 sshd_config 會被蓋回去）。
ITEMS=(
    'install/base-packages.sh|基本套件（移除 open-vm-tools）|安裝|1|apt dnf pacman'
    'system/install-files.sh|同步 files/ 到 /etc、/root、/scripts（apt 另含 files-apt/）|系統|1|apt dnf pacman'
    'security/ssh-port.sh|設定 sshd port|安全|1|apt dnf pacman'
    'install/ldu.sh|ldu（依大小排序的 du）|安裝|1|apt dnf pacman'
    'security/ufw.sh|UFW 放行 SSH port（不啟用）|安全|1|apt pacman'
    'security/firewalld.sh|firewalld 放行 SSH port（不啟用）|安全|1|dnf'
    'system/locale.sh|locale en_US.UTF-8|系統|1|apt dnf pacman'
    'system/timezone.sh|時區|系統|1|apt dnf pacman'
    'system/hostname.sh|主機名稱|系統|1|apt dnf pacman'
    'install/shfmt.sh|shfmt|安裝|1|apt dnf pacman'
    'system/rc-local.sh|rc-local（開機補產 SSH host keys）|系統|1|apt dnf pacman'
    'install/7zip.sh|7-Zip|安裝|1|apt dnf pacman'
    'install/cat-motd.sh|貓咪 MOTD|安裝|1|apt'
    'tuning/disable-ipv6.sh|關閉 IPv6（sysctl）|調校|1|apt dnf pacman'
    'system/disable-motds.sh|關閉預設 MOTD 腳本|系統|1|apt'
    'tuning/thp-service.sh|setup-thp 服務（THP 與 overcommit）|調校|1|apt dnf pacman'
    'install/extra-packages.sh|編譯與監控用額外套件|安裝|0|apt dnf pacman'
    'install/docker.sh|Docker Engine|安裝|0|apt dnf pacman'
    'install/ufw-docker.sh|ufw-docker|安裝|0|apt'
    'install/nginx.sh|Nginx（HTTP/3，編譯安裝）|安裝|0|apt'
    'install/nginx-legacy.sh|Nginx（無 HTTP/3，編譯安裝）|安裝|0|apt'
    'install/acme.sh|acme.sh|安裝|0|apt dnf pacman'
    'install/nodejs.sh|Node.js 24|安裝|0|apt dnf pacman'
    'install/python.sh|Python 3.12|安裝|0|apt'
    'install/php8.sh|PHP 8.4|安裝|0|apt'
    'install/mariadb.sh|MariaDB 11.7.2|安裝|0|apt'
    'install/nvidia-dependencies.sh|NVIDIA 驅動與 CUDA（x86_64）|安裝|0|apt'
    'install/cron-scripts.sh|cron.daily 排程（逐一詢問）|安裝|0|apt dnf'
    'system/upgrade-packages.sh|更新並升級套件（apt 或 dnf）|系統|0|apt dnf pacman'
)

usage() {
    cat <<'EOF'
Usage: setup.sh [--defaults | --select a,b,c | --list | --help]

  (無參數)        互動選單，勾選要執行的步驟（需要 tty）
  --defaults      不出選單，直接執行預設勾選的步驟
  --select a,b,c  不出選單，只執行指定步驟（短名見 --list）
  --list          列出所有步驟的短名、分類、預設與支援平台（目前平台不支援的標 no），然後結束

選單按鍵：上下/jk 移動，空白切換，a 全選，n 全不選，Enter 開始，q/Esc 取消。
環境變數 SSH_PORT、TIMEZONE、HOSTNAME_NEW、EMAIL 已設定時不會再問。
EOF
}

mode=menu
chosen=""
while (($#)); do
    case "$1" in
    -h | --help)
        usage
        exit 0
        ;;
    --defaults) mode=defaults ;;
    --list) mode=list ;;
    --select)
        (($# >= 2)) || die '--select needs a comma-separated list'
        mode=select
        chosen="$2"
        shift
        ;;
    --select=*)
        mode=select
        chosen="${1#--select=}"
        ;;
    *) die "Unknown option: $1 (see --help)" ;;
    esac
    shift
done

if [[ "${mode}" == list ]] && ! (detect_os) 2>/dev/null; then
    PKG=''
else
    detect_os
fi
menu_load "${ITEMS[@]}"

if [[ "${mode}" == list ]]; then
    printf '平台：%s\n' "${PKG:-未知}"
    printf '%-24s %-6s %-5s %-8s %s\n' SHORT 分類 預設 平台 支援
    for i in "${!T_SCRIPT[@]}"; do
        default=no
        if ((T_DEF[i] == 1)); then default=yes; fi
        supported=no
        if ((T_OK[i] == 1)); then supported=yes; fi
        printf '%-24s %-6s %-5s %-8s %s\n' "${T_SHORT[i]}" "${T_CAT[i]}" "${default}" "${T_PLAT[i]}" "${supported}"
    done
    exit 0
fi

if [[ "${mode}" == select ]]; then
    menu_set_all 0
    IFS=',' read -r -a names <<<"${chosen}"
    for name in "${names[@]}"; do
        found=0
        for i in "${!T_SHORT[@]}"; do
            if [[ "${T_SHORT[i]}" == "${name}" ]]; then
                ((T_OK[i] == 1)) || die "${name} is not supported on ${PKG} (supports: ${T_PLAT[i]})"
                SELECTED[i]=1
                found=1
            fi
        done
        ((found)) || die "Unknown item: ${name:-<empty>} (see --list)"
    done
fi

require_root

if [[ "${mode}" != defaults ]] && [[ ! -t 0 ]] && has_tty; then
    exec </dev/tty
fi

if [[ "${mode}" == menu ]]; then
    has_tty || die 'No tty for the selection menu; rerun with --defaults or --select a,b,c (see --list).'
    rc=0
    menu_run || rc=$?
    if ((rc != 0)); then
        log_yellow '已取消，沒有執行任何步驟。'
        exit 0
    fi
fi

menu_count
if ((MENU_COUNT == 0)); then
    log_yellow '沒有勾選任何步驟。'
    exit 0
fi
menu_print_selected

# 只問被勾選步驟需要的問題；已設環境變數的就跳過。
is_selected() {
    local i
    for i in "${!T_SHORT[@]}"; do
        [[ "${T_SHORT[i]}" == "$1" ]] && ((SELECTED[i] == 1)) && return 0
    done
    return 1
}
if is_selected ssh-port || is_selected ufw || is_selected firewalld; then
    ask_default SSH_PORT 'Please enter SSH port' '' valid_port
    export SSH_PORT
fi
if is_selected timezone; then
    ask_default TIMEZONE 'Please enter timezone' Asia/Taipei valid_timezone
    export TIMEZONE
fi
if is_selected hostname; then
    ask_default HOSTNAME_NEW 'Please enter hostname' "$(hostname)" valid_hostname
    export HOSTNAME_NEW
fi
if is_selected acme; then
    ask_default EMAIL '請輸入email'
    export EMAIL
fi

ok=()
failed=()
for i in "${!T_SCRIPT[@]}"; do
    ((SELECTED[i] == 1)) || continue
    log_green "==> ${T_SCRIPT[i]}"
    if "./scripts/${T_SCRIPT[i]}"; then
        ok+=("${T_SHORT[i]}")
    else
        log_red "!! ${T_SCRIPT[i]} failed (exit $?)"
        failed+=("${T_SHORT[i]}")
    fi
done

log_green "成功 (${#ok[@]})：${ok[*]:-無}"
if ((${#failed[@]})); then
    log_red "失敗 (${#failed[@]})：${failed[*]}"
    exit 1
fi
log_green 'Done, make sure to reboot!'
