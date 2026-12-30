#!/usr/bin/env bash
set -Eeuo pipefail
CONFIG_DIR="/etc/kyamz-ptero-guard"
CONFIG_FILE="$CONFIG_DIR/cloudflare.env"
API="https://api.cloudflare.com/client/v4"
mkdir -p "$CONFIG_DIR"; chmod 700 "$CONFIG_DIR"
need_cmd() { command -v "$1" >/dev/null 2>&1 || { echo "Perlu command: $1"; exit 1; }; }
need_cmd curl; need_cmd jq
api_call() {
  local method="$1" endpoint="$2" data="${3:-}"
  if [[ -n "$data" ]]; then
    curl -fsS --connect-timeout 8 --max-time 25 -X "$method" "$API$endpoint" \
      -H "Authorization: Bearer $CF_API_TOKEN" -H 'Content-Type: application/json' --data "$data"
  else
    curl -fsS --connect-timeout 8 --max-time 25 -X "$method" "$API$endpoint" \
      -H "Authorization: Bearer $CF_API_TOKEN" -H 'Content-Type: application/json'
  fi
}
load_config() {
  [[ -r "$CONFIG_FILE" ]] || return 1
  # File is created by this script and mode 0600.
  # shellcheck disable=SC1090
  source "$CONFIG_FILE"
  [[ -n "${CF_API_TOKEN:-}" && -n "${CF_ZONE_ID:-}" ]]
}
save_config() {
  umask 077
  printf 'CF_API_TOKEN=%q\nCF_ZONE_ID=%q\nCF_ZONE_NAME=%q\n' \
    "$CF_API_TOKEN" "$CF_ZONE_ID" "$CF_ZONE_NAME" > "$CONFIG_FILE"
  chmod 600 "$CONFIG_FILE"
}
configure() {
  local verify zones count choice zone
  read -r -s -p "Cloudflare API Token (input tersembunyi): " CF_API_TOKEN; echo
  [[ -n "$CF_API_TOKEN" ]] || { echo "Token kosong."; return 1; }
  verify="$(api_call GET "/user/tokens/verify")" || { echo "Validasi token gagal."; return 1; }
  [[ "$(jq -r '.success' <<<"$verify")" == "true" ]] || { echo "Token ditolak Cloudflare."; return 1; }
  zones="$(api_call GET "/zones?per_page=50&status=active")"
  [[ "$(jq -r '.success' <<<"$zones")" == "true" ]] || { echo "Gagal mengambil daftar Zone."; return 1; }
  count="$(jq '.result | length' <<<"$zones")"
  (( count > 0 )) || { echo "Tidak ada domain aktif pada akun ini."; return 1; }
  echo "Domain tersedia:"
  jq -r '.result | to_entries[] | "(.key + 1). (.value.name)"' <<<"$zones"
  read -r -p "Pilih nomor domain: " choice
  [[ "$choice" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= count )) || { echo "Pilihan tidak valid."; return 1; }
  zone="$(jq -c --argjson i "$((choice - 1))" '.result[$i]' <<<"$zones")"
  CF_ZONE_ID="$(jq -r '.id' <<<"$zone")"
  CF_ZONE_NAME="$(jq -r '.name' <<<"$zone")"
  save_config
  echo "Cloudflare terhubung. Token disimpan di $CONFIG_FILE (permission 600)."
}
valid_hostname() {
  [[ "$1" =~ ^([A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,63}$ ]]
}
upsert_a_record() {
  local fqdn="$1" ip="$2" proxied="$3" existing id payload response
  valid_hostname "$fqdn" || { echo "Hostname tidak valid."; return 1; }
  source "$CONFIG_FILE"
  existing="$(api_call GET "/zones/$CF_ZONE_ID/dns_records?type=A&name=$fqdn")"
  payload="$(jq -cn --arg type A --arg name "$fqdn" --arg content "$ip" --argjson proxied "$proxied" '{type:$type,name:$name,content:$content,ttl:1,proxied:$proxied}')"
  id="$(jq -r '.result[0].id // empty' <<<"$existing")"
  if [[ -n "$id" ]]; then
    response="$(api_call PATCH "/zones/$CF_ZONE_ID/dns_records/$id" "$payload")"
  else
    response="$(api_call POST "/zones/$CF_ZONE_ID/dns_records" "$payload")"
  fi
  [[ "$(jq -r '.success' <<<"$response")" == "true" ]] || { jq -r '.errors[]?.message' <<<"$response"; return 1; }
  echo "DNS A berhasil disimpan: $fqdn -> $ip (proxied=$proxied)"
}
main() {
  if ! load_config; then configure; else echo "Zone tersimpan: $CF_ZONE_NAME"; fi
  echo
  echo "[1] Buat/perbarui DNS A record"
  echo "[2] Ganti akun/Zone Cloudflare"
  echo "[0] Kembali"
  read -r -p "Pilih: " action
  case "$action" in
    1)
      source "$CONFIG_FILE"
      public_ip="$(curl -4fsS --connect-timeout 4 --max-time 8 https://api.ipify.org)"
      read -r -p "Hostname lengkap (contoh panel.domain.tld): " hostname
      echo "Proxy Cloudflare hanya untuk HTTP(S) yang didukung. Wings/SFTP TCP jangan di-proxy biasa."
      read -r -p "Aktifkan proxy untuk hostname HTTP(S)? [y/N]: " proxy_choice
      proxied=false; [[ "$proxy_choice" =~ ^[Yy]$ ]] && proxied=true
      upsert_a_record "$hostname" "$public_ip" "$proxied"
      ;;
    2) rm -f "$CONFIG_FILE"; configure;;
    0) return 0;;
    *) echo "Pilihan tidak valid.";;
  esac
}
main "$@"
