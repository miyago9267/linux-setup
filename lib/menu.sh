#!/usr/bin/env bash
# 勾選選單：由 setup.sh source。項目格式「腳本|名稱|分類|預設(0/1)|平台」，有 fzf 用 fzf，否則用原生選單；按鍵從 /dev/tty 讀。
# 操作：上下 / j k 移動，空白切換，a 全選，n 全不選，Enter 開始，q 或 Esc 取消。

MENU_ACTIVE=0
MENU_CUR=0
MENU_VIEW=0

# menu_load ITEM...：建立 T_*（依傳入順序，即執行順序）、SELECTED、ORDER（依分類分組的顯示順序）。
# 目前平台（PKG）不支援的項目 T_OK=0：不勾選、不進 ORDER（選單不顯示）。
menu_load() {
    local line i c cats=" "
    T_SCRIPT=() T_SHORT=() T_NAME=() T_CAT=() T_DEF=() T_PLAT=() T_OK=() SELECTED=() ORDER=()
    for line in "$@"; do
        i=${#T_SCRIPT[@]}
        IFS='|' read -r "T_SCRIPT[i]" "T_NAME[i]" "T_CAT[i]" "T_DEF[i]" "T_PLAT[i]" <<<"${line}"
        T_SHORT[i]="$(basename "${T_SCRIPT[i]}" .sh)"
        T_OK[i]=0
        # shellcheck disable=SC2086
        if platform_supported ${T_PLAT[i]}; then T_OK[i]=1; fi
        SELECTED[i]=$((T_DEF[i] * T_OK[i]))
        [[ "${cats}" == *" ${T_CAT[i]} "* ]] || cats+="${T_CAT[i]} "
    done
    for c in ${cats}; do
        for i in "${!T_SCRIPT[@]}"; do
            if [[ "${T_CAT[i]}" == "${c}" ]] && ((T_OK[i] == 1)); then ORDER+=("${i}"); fi
        done
    done
}

menu_count() {
    local s
    MENU_COUNT=0
    for s in "${SELECTED[@]}"; do MENU_COUNT=$((MENU_COUNT + s)); done
}

# menu_set_all 0|1：全選或全不選。
menu_set_all() {
    local i
    for i in "${!SELECTED[@]}"; do SELECTED[i]=$(($1 * T_OK[i])); done
}

# 印出被勾選的項目（執行順序）。
menu_print_selected() {
    local i
    menu_count
    log_green "將執行 ${MENU_COUNT} 個步驟："
    for i in "${!T_SCRIPT[@]}"; do
        if ((SELECTED[i] == 1)); then printf '  - %s  %s\n' "${T_SHORT[i]}" "${T_NAME[i]}"; fi
    done
}

# 從 start 起算，在 budget 行內最多容納到第幾個顯示位置（分類標題各佔一行），結果放 FIT_END。
menu_fit_end() {
    local start=$1 budget=$2 prev_cat="" lines=0 p add
    FIT_END=$((start - 1))
    ((start > 0)) && prev_cat="${T_CAT[ORDER[start - 1]]}"
    for ((p = start; p < ${#ORDER[@]}; p++)); do
        add=1
        [[ "${T_CAT[ORDER[p]]}" != "${prev_cat}" ]] && add=2
        ((lines + add > budget)) && break
        lines=$((lines + add))
        prev_cat="${T_CAT[ORDER[p]]}"
        FIT_END=${p}
    done
}

menu_draw() {
    local total=${#ORDER[@]} avail p i prev_cat="" check cursor
    avail=$(($(tput lines 2>/dev/null || echo 24) - 9))
    ((avail >= 3)) || avail=3

    ((MENU_CUR < MENU_VIEW)) && MENU_VIEW=${MENU_CUR}
    menu_fit_end "${MENU_VIEW}" "${avail}"
    while ((MENU_CUR > FIT_END && MENU_VIEW < MENU_CUR)); do
        MENU_VIEW=$((MENU_VIEW + 1))
        menu_fit_end "${MENU_VIEW}" "${avail}"
    done

    printf '\033[1m  linux-setup：選擇要執行的步驟\033[0m\033[K\n'
    printf '  上下/jk 移動 | 空白 切換 | \033[32ma\033[0m 全選 | \033[31mn\033[0m 全不選 | \033[33mEnter\033[0m 開始 | \033[31mq/Esc\033[0m 取消\033[K\n\n'

    if ((MENU_VIEW > 0)); then
        printf '  \033[36m↑ (還有 %d 項隱藏)\033[0m\033[K\n' "${MENU_VIEW}"
    else
        printf '\033[K\n'
    fi
    ((MENU_VIEW > 0)) && prev_cat="${T_CAT[ORDER[MENU_VIEW - 1]]}"
    for ((p = MENU_VIEW; p <= FIT_END; p++)); do
        i=${ORDER[p]}
        if [[ "${T_CAT[i]}" != "${prev_cat}" ]]; then
            printf '  \033[36m── %s ──\033[0m\033[K\n' "${T_CAT[i]}"
            prev_cat="${T_CAT[i]}"
        fi
        check=" "
        ((SELECTED[i] == 1)) && check=$'\033[32mx\033[0m'
        cursor="  "
        ((p == MENU_CUR)) && cursor=$'\033[33m>\033[0m '
        printf '  %s [%s] %s\033[K\n' "${cursor}" "${check}" "${T_NAME[i]}"
    done
    if ((FIT_END < total - 1)); then
        printf '  \033[36m↓ (還有 %d 項隱藏)\033[0m\033[K\n' $((total - 1 - FIT_END))
    else
        printf '\033[K\n'
    fi
    menu_count
    printf '  已選擇 \033[32m%d\033[0m / %d 項\033[K\n\033[J' "${MENU_COUNT}" "${#ORDER[@]}"
}

menu_cleanup() {
    ((MENU_ACTIVE)) || return 0
    MENU_ACTIVE=0
    tput cnorm 2>/dev/null || true
    tput rmcup 2>/dev/null || true
    stty sane </dev/tty 2>/dev/null || true
}

# 原生選單：0 = 確認，1 = 取消。
menu_native() {
    local total=${#ORDER[@]} key seq
    MENU_CUR=0
    MENU_VIEW=0
    MENU_ACTIVE=1
    trap menu_cleanup EXIT
    tput civis 2>/dev/null || true
    tput smcup 2>/dev/null || true
    clear
    while true; do
        tput cup 0 0 2>/dev/null || printf '\033[H'
        menu_draw
        IFS= read -rsn1 key </dev/tty || key=q
        case "${key}" in
        $'\x1b')
            seq=""
            read -rsn2 -t 0.3 seq </dev/tty || true
            case "${seq}" in
            '[A' | 'OA') MENU_CUR=$(((MENU_CUR - 1 + total) % total)) ;;
            '[B' | 'OB') MENU_CUR=$(((MENU_CUR + 1) % total)) ;;
            '') menu_cleanup && return 1 ;;
            esac
            ;;
        ' ') SELECTED[ORDER[MENU_CUR]]=$((1 - SELECTED[ORDER[MENU_CUR]])) ;;
        j) MENU_CUR=$(((MENU_CUR + 1) % total)) ;;
        k) MENU_CUR=$(((MENU_CUR - 1 + total) % total)) ;;
        a) menu_set_all 1 ;;
        n) menu_set_all 0 ;;
        '' | $'\r')
            menu_cleanup
            return 0
            ;;
        q)
            menu_cleanup
            return 1
            ;;
        esac
    done
}

# fzf 選單：0 = 確認，1 = 取消，2 = fzf 無法使用（改走原生選單）。
menu_fzf() {
    local parts=() action p i out status idx
    for p in "${!ORDER[@]}"; do
        i=${ORDER[p]}
        if ((SELECTED[i] == 1)); then parts+=(toggle); fi
        if ((p < ${#ORDER[@]} - 1)); then parts+=(down); fi
    done
    action="$(IFS=+; echo "${parts[*]}")"
    out="$(
        for i in "${ORDER[@]}"; do
            printf '%s\t[%s] %s (%s)\n' "${i}" "${T_CAT[i]}" "${T_NAME[i]}" "${T_SHORT[i]}"
        done | fzf --multi --height=100% --layout=reverse --border \
            --delimiter=$'\t' --with-nth=2 \
            --marker='✓ ' --pointer='▶ ' --prompt='執行 > ' \
            --header='Space 選取  Ctrl-A 全選  Ctrl-N 清除  Enter 開始  Esc 取消' \
            --bind='space:toggle+down' --bind='ctrl-a:select-all' --bind='ctrl-n:deselect-all' \
            --bind="load:${action}" 2>/dev/tty
    )" && status=0 || status=$?
    case "${status}" in
    0) ;;
    130) return 1 ;;
    *) return 2 ;;
    esac
    menu_set_all 0
    while IFS=$'\t' read -r idx _; do
        [[ -z "${idx}" ]] || SELECTED[idx]=1
    done <<<"${out}"
}

# menu_run：互動選單，0 = 確認，1 = 取消。
menu_run() {
    local status=0
    if command -v fzf >/dev/null; then
        menu_fzf || status=$?
        ((status == 2)) || return "${status}"
    fi
    menu_native
}
