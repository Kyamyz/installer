#!/usr/bin/env bash
set -Eeuo pipefail
CONFIG_DIR="/etc/pterodactyl"
log(){ printf '\n[KYAMZ] %s\n' "$*"; }
die(){ echo "[ERROR] $*" >&2; exit 1; }
(( EUID == 0 )) || die "Jalankan sebagai root."
command -v curl >/dev/null 2>&1 || die "curl belum tersedia."
command -v jq >/dev/null 2>&1 || { apt-get update && apt-get install -y jq; }
[[ -f /var/www/pterodactyl/artisan ]] || die "Panel tidak ditemukan di /var/www/pterodactyl."
[[ -x /usr/local/bin/wings ]] || die "Binary Wings belum terpasang. Jalankan menu Install Wings dahulu."
[[ ! -f "$CONFIG_DIR/config.yml" ]] || die "$CONFIG_DIR/config.yml sudah ada; tidak akan ditimpa."

read -r -p "URL Panel (contoh https://panel.domain.tld): " PANEL_URL
PANEL_URL="${PANEL_URL%/}"
[[ "$PANEL_URL" =~ ^https?://[A-Za-z0-9.-]+(:[0-9]+)?$ ]] || die "URL Panel tidak valid."
read -r -s -p "Application API token (input tersembunyi): " API_TOKEN; echo
[[ -n "$API_TOKEN" ]] || die "API token kosong."
read -r -p "Nama Location [Indonesia]: " LOC_DESC
LOC_DESC="${LOC_DESC:-Indonesia}"
read -r -p "Kode Location [id-1]: " LOC_CODE
LOC_CODE="${LOC_CODE:-id-1}"
read -r -p "Nama Node [Node-1]: " NODE_NAME
NODE_NAME="${NODE_NAME:-Node-1}"
read -r -p "FQDN/IP yang dipakai Panel untuk Wings: " NODE_FQDN
[[ -n "$NODE_FQDN" ]] || die "FQDN/IP wajib diisi."
read -r -p "Scheme Wings (http/https) [http]: " SCHEME
SCHEME="${SCHEME:-http}"
[[ "$SCHEME" == "http" || "$SCHEME" == "https" ]] || die "Scheme harus http atau https."
read -r -p "Wings berada di belakang proxy? [y/N]: " PROXY_CHOICE
BEHIND_PROXY=false; [[ "$PROXY_CHOICE" =~ ^[Yy]$ ]] && BEHIND_PROXY=true
read -r -p "IP interface lokal VPS untuk allocation: " ALLOC_IP
[[ "$ALLOC_IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || die "IPv4 allocation tidak valid."
read -r -p "IP publik / alias yang ditampilkan ke pengguna (opsional): " ALLOC_ALIAS
read -r -p "Port range allocations [3000-5000]: " PORT_RANGE
PORT_RANGE="${PORT_RANGE:-3000-5000}"
[[ "$PORT_RANGE" =~ ^[0-9]{1,5}(-[0-9]{1,5})?$ ]] || die "Format port/range tidak valid."
PORT_START="${PORT_RANGE%%-*}"
PORT_END="${PORT_RANGE#*-}"
[[ "$PORT_START" =~ ^[0-9]+$ && "$PORT_END" =~ ^[0-9]+$ ]] || die "Range port tidak valid."
(( PORT_START >= 1025 && PORT_END <= 65535 && PORT_END >= PORT_START )) || die "Range harus berada di 1025–65535."
read -r -p "Wings API port [8080]: " WINGS_PORT
WINGS_PORT="${WINGS_PORT:-8080}"
read -r -p "SFTP port [2022]: " SFTP_PORT
SFTP_PORT="${SFTP_PORT:-2022}"
[[ "$WINGS_PORT" =~ ^[0-9]+$ && "$SFTP_PORT" =~ ^[0-9]+$ ]] || die "Port daemon tidak valid."
MEMORY_MB="$(awk '/MemTotal/ {printf "%d", $2/1024}' /proc/meminfo)"
DISK_MB="$(df -Pm / | awk 'NR==2 {print $2}')"
read -r -p "Limit RAM Node MiB [$MEMORY_MB]: " NODE_MEMORY
NODE_MEMORY="${NODE_MEMORY:-$MEMORY_MB}"
read -r -p "Limit Disk Node MiB [$DISK_MB]: " NODE_DISK
NODE_DISK="${NODE_DISK:-$DISK_MB}"
[[ "$NODE_MEMORY" =~ ^[0-9]+$ && "$NODE_DISK" =~ ^[0-9]+$ ]] || die "Limit resource harus angka."

API="$PANEL_URL/api/application"
api(){
  local method="$1" path="$2" data="${3:-}"
  if [[ -n "$data" ]]; then
    curl -fsS --connect-timeout 10 --max-time 60 -X "$method" "$API$path" \
      -H "Authorization: Bearer $API_TOKEN" -H "Accept: application/json" \
      -H "Content-Type: application/json" --data "$data"
  else
    curl -fsS --connect-timeout 10 --max-time 60 -X "$method" "$API$path" \
      -H "Authorization: Bearer $API_TOKEN" -H "Accept: application/json"
  fi
}
log "Memvalidasi Application API token..."
api GET "/locations?per_page=100" >/dev/null || die "API gagal. Pastikan token Application API dan scope Locations/Nodes/Allocations tersedia."
locations="$(api GET "/locations?per_page=100")"
loc_id="$(jq -r --arg c "$LOC_CODE" '.data[]?.attributes | select(.short=="\($c)") | .id' <<<"$locations" | head -n1)"
if [[ -z "$loc_id" ]]; then
  payload="$(jq -cn --arg short "$LOC_CODE" --arg desc "$LOC_DESC" '{short:$short,long:$desc}')"
  response="$(api POST "/locations" "$payload")" || die "Gagal membuat Location."
  loc_id="$(jq -r '.attributes.id // empty' <<<"$response")"
fi
[[ "$loc_id" =~ ^[0-9]+$ ]] || die "ID Location tidak terbaca."

nodes="$(api GET "/nodes?per_page=100")"
existing="$(jq -r --arg n "$NODE_NAME" '.data[]?.attributes | select(.name==$n) | .id' <<<"$nodes" | head -n1)"
if [[ -n "$existing" ]]; then
  die "Node bernama '$NODE_NAME' sudah ada (ID $existing). Tidak membuat duplikat; gunakan nama lain atau kelola node lama."
fi
payload="$(jq -cn --arg name "$NODE_NAME" --argjson location "$loc_id" --arg fqdn "$NODE_FQDN" \
  --arg scheme "$SCHEME" --argjson proxy "$BEHIND_PROXY" --argjson memory "$NODE_MEMORY" \
  --argjson disk "$NODE_DISK" --argjson listen "$WINGS_PORT" --argjson sftp "$SFTP_PORT" \
  '{name:$name,location_id:$location,fqdn:$fqdn,scheme:$scheme,behind_proxy:$proxy,maintenance_mode:false,memory:$memory,memory_overallocate:0,disk:$disk,disk_overallocate:0,upload_size:100,daemon_listen:$listen,daemon_sftp:$sftp,daemon_base:"/var/lib/pterodactyl/volumes",public:true}')"
node_response="$(api POST "/nodes" "$payload")" || die "Gagal membuat Node. Periksa FQDN, resource limit, dan API permission."
node_id="$(jq -r '.attributes.id // empty' <<<"$node_response")"
[[ "$node_id" =~ ^[0-9]+$ ]] || die "ID Node tidak terbaca."

ports_json="$(jq -cn --argjson start "$PORT_START" --argjson end "$PORT_END" '[range($start; $end + 1; 1000) as $s | [$s, (if $s + 999 > $end then $end else $s + 999 end)] | "\(.[0])-\(.[1])"]')"
if (( PORT_START == PORT_END )); then ports_json="$(jq -cn --arg p "$PORT_START" '[$p]')"; fi
alloc_payload="$(jq -cn --arg ip "$ALLOC_IP" --arg alias "$ALLOC_ALIAS" --argjson ports "$ports_json" '{ip:$ip,ports:$ports} + (if $alias=="" then {} else {alias:$alias} end)')"
api POST "/nodes/$node_id/allocations" "$alloc_payload" >/dev/null || {
  echo "[ERROR] Node ID $node_id berhasil dibuat, tetapi allocation gagal."
  echo "Periksa IP interface lokal, port range, dan permission allocations. Node tidak dihapus otomatis."
  exit 1
}

log "Mengambil konfigurasi Wings dari Panel API..."
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
api GET "/nodes/$node_id/configuration" | jq '.' > "$tmp" || die "Gagal mengambil konfigurasi Wings."
jq -e '.uuid and .token_id and .token and .api and .system' "$tmp" >/dev/null || die "Payload konfigurasi Wings tidak lengkap."
install -d -m 0700 "$CONFIG_DIR"
install -m 0600 "$tmp" "$CONFIG_DIR/config.yml"
unset API_TOKEN
if systemctl is-active --quiet wings 2>/dev/null; then
  systemctl restart wings
else
  systemctl enable --now wings
fi
sleep 3
if systemctl is-active --quiet wings; then
  log "Wings service aktif. Verifikasi koneksi Node dari Panel masih diperlukan."
else
  systemctl --no-pager --full status wings || true
  die "Konfigurasi tersimpan, tetapi service Wings gagal aktif. Periksa journalctl -u wings."
fi
printf '\nSelesai membuat Node.\n'
printf 'Location ID : %s\nNode ID     : %s\nAllocation  : %s (%s)\n' "$loc_id" "$node_id" "$PORT_RANGE" "$ALLOC_IP"
echo "NAT: pastikan Boxd memetakan port Wings $WINGS_PORT, SFTP $SFTP_PORT, dan setiap allocation port yang dipakai server."
echo "Alias publik hanya label di Panel; alias tidak membuat port forwarding."
echo
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "$SCRIPT_DIR/egg-import.sh" ]]; then
  echo "[KYAMZ] Melanjutkan impor Egg Node.js dan Python..."
  bash "$SCRIPT_DIR/egg-import.sh" || echo "[PERINGATAN] Node berhasil dibuat, tetapi impor Egg belum selesai. Jalankan menu 8 untuk mencoba lagi."
else
  echo "[PERINGATAN] Modul egg-import.sh tidak ditemukan. Jalankan menu 8 setelah modul tersedia."
fi
