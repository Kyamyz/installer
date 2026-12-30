#!/usr/bin/env bash
# Sourced by system-detect.sh or run directly.
set -Eeuo pipefail

is_ipv4() {
  local ip="$1" a b c d
  [[ "$ip" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || return 1
  IFS=. read -r a b c d <<< "$ip"
  (( a <= 255 && b <= 255 && c <= 255 && d <= 255 ))
}
is_non_public_ipv4() {
  local ip="$1" a b
  is_ipv4 "$ip" || return 1
  IFS=. read -r a b _ _ <<< "$ip"
  (( a == 10 || a == 127 || a == 0 ||
     (a == 169 && b == 254) ||
     (a == 172 && b >= 16 && b <= 31) ||
     (a == 192 && b == 168) ||
     (a == 100 && b >= 64 && b <= 127) ))
}
local_ipv4() {
  local ip=""
  if command -v ip >/dev/null 2>&1; then
    ip="$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1);exit}}' || true)"
  fi
  if ! is_ipv4 "$ip" && command -v hostname >/dev/null 2>&1; then
    ip="$(hostname -I 2>/dev/null | tr ' ' '\n' | grep -E '^[0-9]{1,3}(\.[0-9]{1,3}){3}$' | grep -v '^127\.' | head -n1 || true)"
  fi
  printf '%s' "$ip"
}
public_ipv4() {
  local ip=""
  if command -v curl >/dev/null 2>&1; then
    ip="$(curl -4fsS --connect-timeout 4 --max-time 8 https://api.ipify.org 2>/dev/null || true)"
  fi
  is_ipv4 "$ip" && printf '%s' "$ip"
}
detect_nat() {
  local local_ip="$1" virt="$2"
  if ! is_ipv4 "$local_ip"; then
    printf 'unknown|Alamat IPv4 lokal tidak terdeteksi'; return
  fi
  if ! is_non_public_ipv4 "$local_ip"; then
    printf 'likely-public|Interface memiliki IPv4 publik (%s)' "$local_ip"; return
  fi
  case "$virt" in
    lxc|openvz|systemd-nspawn|docker|podman)
      printf 'nat-candidate|Alamat privat pada lingkungan %s (%s)' "$virt" "$local_ip"; return ;;
  esac
  printf 'nat-candidate|Alamat interface privat/CGNAT (%s); konfirmasi port mapping ke provider' "$local_ip"
}
