#!/usr/bin/env bash
set -Eeuo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=core/nat-detect.sh
source "$ROOT_DIR/core/nat-detect.sh"
. /etc/os-release 2>/dev/null || true
printf '\n=== KYAMZ PTERO GUARD: VPS REPORT ===\n'
printf 'OS          : %s\n' "${PRETTY_NAME:-Unknown}"
printf 'Kernel      : %s\n' "$(uname -r)"
printf 'Architecture: %s\n' "$(uname -m)"
printf 'CPU         : %s vCPU\n' "$(nproc 2>/dev/null || echo '?')"
printf 'RAM         : %s\n' "$(awk '/MemTotal/ {printf "%.1f GiB", $2/1048576}' /proc/meminfo 2>/dev/null || echo '?')"
printf 'Disk /      : %s\n' "$(df -hP / 2>/dev/null | awk 'NR==2 {print $2 " total, " $4 " free"}')"
virt="$(systemd-detect-virt 2>/dev/null || echo none)"
lip="$(local_ipv4)"
pip="$(public_ipv4 || true)"
IFS='|' read -r classification reason <<< "$(detect_nat "$lip" "$virt")"
printf 'Virtualization: %s\n' "$virt"
printf 'Local IPv4  : %s\n' "${lip:-unknown}"
printf 'Public IPv4 : %s\n' "${pip:-unknown}"
printf 'Network     : %s (%s)\n' "$classification" "$reason"
printf '\nCatatan: deteksi NAT bersifat indikatif. Verifikasi port mapping dari provider sebelum mengaktifkan Wings.\n'
