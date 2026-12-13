#!/usr/bin/env bash
#
#  turdusra1n — interactive helper
#

clear

set -eo pipefail
trap 'echo -e "\e[1;4;31m[!] Error on line $LINENO\e[0m" >&2' ERR

# ── Colors ─────────────────────────────────────────────────────────────
C_RESET=$'\e[0m'
C_BOLD=$'\e[1m'
C_DIM=$'\e[2m'
C_RED=$'\e[1;31m'
C_GREEN=$'\e[1;32m'
C_YELLOW=$'\e[1;33m'
C_BLUE=$'\e[1;34m'
C_MAGENTA=$'\e[1;35m'
C_CYAN=$'\e[1;36m'
C_WHITE=$'\e[1;37m'

# ── Visual helpers ─────────────────────────────────────────────────────
banner() {
    local w=58
    echo
    echo -e "${C_CYAN}╔$(printf '═%.0s' $(seq 1 $w))╗${C_RESET}"
    echo -e "${C_CYAN}║${C_RESET}   ${C_WHITE}${C_BOLD}turdusra1n${C_RESET} ${C_DIM}·${C_RESET} ${C_WHITE}interactive helper${C_RESET}$(printf ' %.0s' $(seq 1 24))${C_CYAN}║${C_RESET}"
    echo -e "${C_CYAN}╚$(printf '═%.0s' $(seq 1 $w))╝${C_RESET}"
    echo
}

info()    { echo -e "\n${C_BLUE}${C_BOLD}[*]${C_RESET} ${C_WHITE}$*${C_RESET}"; }
success() { echo -e "${C_GREEN}${C_BOLD}[✓]${C_RESET} ${C_GREEN}$*${C_RESET}"; }
warn()    { echo -e "${C_YELLOW}${C_BOLD}[!]${C_RESET} ${C_YELLOW}$*${C_RESET}"; }
err()     { echo -e "${C_RED}${C_BOLD}[✗]${C_RESET} ${C_RED}$*${C_RESET}" >&2; }
step()    { echo; echo -e "${C_MAGENTA}${C_BOLD}━━━ $* ━━━${C_RESET}"; }

prompt_yes() {
    local answer
    read -r -p "$(printf '%b' "${C_YELLOW}▶ $1 (y/n): ${C_RESET}")" answer
    [[ "$answer" == [yY] ]]
}

pause_continue() {
    prompt_yes "Continue?"
}

# ── Start ──────────────────────────────────────────────────────────────
banner

nix-shell -p usbmuxd --run "sudo usbmuxd" || true

echo
echo -e "${C_YELLOW}${C_BOLD}[*]${C_RESET} ${C_BOLD}Please enter DFU mode!${C_RESET}"
pause_continue || exit 1

echo
echo -e "${C_BLUE}${C_BOLD}[*]${C_RESET} ${C_WHITE}Choose ipsw:${C_RESET}"
PS3="$(printf '%b' "${C_YELLOW}▶ ${C_RESET}")"
select ipsw in ./bin/*.ipsw; do
    success "Choosed: $ipsw"
    IPSW=$ipsw
    break
done
[ -n "${IPSW:-}" ] || { err "No IPSW selected"; exit 1; }

echo
echo -e "${C_BLUE}${C_BOLD}[*]${C_RESET} ${C_WHITE}Choose start step:${C_RESET}"
echo -e "  ${C_CYAN}0${C_RESET}) pre-restore (full)"
echo -e "  ${C_CYAN}1${C_RESET}) post-restore"
echo -e "  ${C_CYAN}2${C_RESET}) pteblock"
echo -e "  ${C_CYAN}3${C_RESET}) boot only"
read -r -p "$(printf '%b' "${C_YELLOW}▶ Step [0-3]: ${C_RESET}")" step
case "$step" in 0|1|2|3) ;; *) err "Invalid step"; exit 1;; esac

# ============ PRE-RESTORE (step 0) ============
if [ "$step" -le 0 ]; then
    step "PRE-RESTORE"

    info "Backup old shcblocks and img4"

    mkdir -p block/bckp
    mv -f block/*.bin block/bckp/ 2>/dev/null || true

    mkdir -p image4/bckp
    mv -f image4/*.img4 image4/bckp/ 2>/dev/null || true
    mv -f image4/*.im4p image4/bckp/ 2>/dev/null || true

    info "Getting the shcblock (pre-restore)"
    sudo ./bin/turdusra1n -D
    sudo ./bin/turdus_merula --get-shcblock "$IPSW"

    mv -f block/*.bin block/shcblock2.bin
    sleep 10

    info "Restoring device!"
    sudo ./bin/turdusra1n -D
    sudo ./bin/turdus_merula -o --load-shcblock block/shcblock2.bin "$IPSW"

    pause_continue || exit 1
fi

# ============ POST-RESTORE (step 0-1) ============
if [ "$step" -le 1 ]; then
    step "POST-RESTORE"

    info "Getting the shcblock (post-restore)"

    sudo ./bin/turdusra1n -g

    if prompt_yes "Try again?"; then
        sudo ./bin/turdusra1n -g
    fi

    mkdir -p block/prerestore
    mv -f block/shcblock2.bin block/prerestore/shcblock2.bin 2>/dev/null || true
    mv -f block/*.bin block/shcblock3.bin
fi

# ============ PTEBLOCK (step 0-2) ============
if [ "$step" -le 2 ]; then
    step "PTEBLOCK"

    info "Getting the pteblock!"

    sudo ./bin/turdusra1n -g -i image4/*.img4 -C block/shcblock3.bin || true

    if prompt_yes "Try again?"; then
        sudo ./bin/turdusra1n -g -i image4/*-signed-SEP.img4 -C block/shcblock3.bin
    fi

    mv -f block/shcblock3.bin block/prerestore/shcblock3.bin 2>/dev/null || true
    mv -f block/*.bin block/pteblock.bin

    pause_continue || exit 1
fi

# ============ BOOT (step 0-3) ============
if [ "$step" -le 3 ]; then
    step "BOOT"

    info "Booting the device!"
    sudo ./bin/turdusra1n -TP block/pteblock.bin

    success "Done."
fi