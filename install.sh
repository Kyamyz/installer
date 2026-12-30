#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
VERSION="0.1.0-preview"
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
    *) say "${RED}OS belum divalidasi: ${PRETTY_NAME:-unknown}. Didukung sementara: Ubuntu 22.04/24.04, Debian 12/13.${RESET}"; exit 1 ;;
  esac
}
menu() {
  clear 2>/dev/null || true
  say "${CYAN}╔══════════════════════════════════════════╗"
  say "║          KYAMZ PTERO GUARD               ║"
  say "║             ${VERSION}              ║"
  say "╚══════════════════════════════════════════╝${RESET}"
  printf '\n'
  say "[1] Deteksi spesifikasi & jaringan VPS"
  say "[2] Konfigurasi Cloudflare DNS"
  say "[3] Lihat status konfigurasi"
  say "[0] Keluar"
  printf '\n'
  read -r -p "Pilih menu: " choice
  case "$choice" in
    1) bash "$ROOT_DIR/core/system-detect.sh";;
    2) bash "$ROOT_DIR/core/cloudflare.sh";;
    3) if [[ -f /etc/kyamz-ptero-guard/cloudflare.env ]]; then echo "Cloudflare: konfigurasi tersimpan"; else echo "Cloudflare: belum dikonfigurasi"; fi;;
    0) exit 0;;
    *) echo "Pilihan tidak valid.";;
  esac
  printf '\n'; read -r -p "Tekan Enter untuk kembali..." _
}
need_root
check_os
while true; do menu; done
