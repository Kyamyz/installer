#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
VERSION="0.6.0-preview"
RED=''; GREEN=''; CYAN=''; RESET=''
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  RED=$'\033[31m'; GREEN=$'\033[32m'; CYAN=$'\033[36m'; RESET=$'\033[0m'
fi
say() { printf '%b\n' "$*"; }
need_root() {
  if (( EUID != 0 )); then
    say "${RED}Jalankan sebagai root: sudo bash install.sh${RESET}"
    exit 1
  fi
}
check_os() {
  [[ -r /etc/os-release ]] || { say "OS tidak dikenali."; exit 1; }
  . /etc/os-release
  case "${ID:-}:${VERSION_ID:-}" in
    ubuntu:22.04|ubuntu:24.04|debian:12|debian:13) ;;
    *) say "${RED}OS belum divalidasi: ${PRETTY_NAME:-unknown}. Didukung menu dasar: Ubuntu 22.04/24.04, Debian 12/13.${RESET}"; exit 1 ;;
  esac
}
pause_menu() { printf '\n'; read -r -p "Tekan Enter untuk kembali..." _; }
menu() {
  clear 2>/dev/null || true
  say "${CYAN}╔══════════════════════════════════════════╗"
  say "║          KYAMZ PTERO GUARD               ║"
  say "║             ${VERSION}              ║"
  say "╚══════════════════════════════════════════╝${RESET}"
  printf '\n'
  say "[1] Deteksi spesifikasi & jaringan VPS"
  say "[2] Install Pterodactyl Panel 2.0"
  say "[3] Install Wings"
  say "[4] Install Panel + Wings"
  say "[5] Cloudflare Custom Domain"
  say "[6] Status konfigurasi"
  say "[7] Auto-create Location + Node + Allocations + Wings config + Eggs"
  say "[8] Import / retry Node.js + Python Eggs"
  say "[0] Keluar"
  printf '\n'
  read -r -p "Pilih menu: " choice
  case "$choice" in
    1) bash "$ROOT_DIR/core/system-detect.sh"; pause_menu ;;
    2) bash "$ROOT_DIR/core/panel-install.sh"; pause_menu ;;
    3) bash "$ROOT_DIR/core/wings-install.sh"; pause_menu ;;
    4)
      bash "$ROOT_DIR/core/panel-install.sh"
      bash "$ROOT_DIR/core/wings-install.sh"
      pause_menu
      ;;
    5) bash "$ROOT_DIR/core/cloudflare.sh"; pause_menu ;;
    6)
      if [[ -f /etc/kyamz-ptero-guard/cloudflare.env ]]; then echo "Cloudflare: konfigurasi tersimpan"; else echo "Cloudflare: belum dikonfigurasi"; fi
      [[ -f /var/www/pterodactyl/artisan ]] && echo "Panel: terdeteksi" || echo "Panel: belum terdeteksi"
      [[ -x /usr/local/bin/wings ]] && echo "Wings: binary terpasang" || echo "Wings: belum terpasang"
      [[ -f /etc/pterodactyl/config.yml ]] && echo "Wings config: tersedia" || echo "Wings config: belum tersedia"
      pause_menu
      ;;
    7) bash "$ROOT_DIR/core/node-setup.sh"; pause_menu ;;
    8) bash "$ROOT_DIR/core/egg-import.sh"; pause_menu ;;\n    0) exit 0 ;;
    *) echo "Pilihan tidak valid."; pause_menu ;;
  esac
}
need_root
check_os
while true; do menu; done
