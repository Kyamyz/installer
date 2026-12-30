#!/usr/bin/env bash
set -Eeuo pipefail

log(){ printf '\n[KYAMZ EGGS] %s\n' "$*"; }
die(){ echo "[ERROR] $*" >&2; exit 1; }
(( EUID == 0 )) || die "Jalankan sebagai root."
command -v curl >/dev/null 2>&1 || die "curl belum tersedia."
command -v jq >/dev/null 2>&1 || { apt-get update && apt-get install -y jq; }

read -r -p "URL Panel (contoh https://panel.domain.tld): " PANEL_URL
PANEL_URL="${PANEL_URL%/}"
[[ "$PANEL_URL" =~ ^https?://[A-Za-z0-9.-]+(:[0-9]+)?$ ]] || die "URL Panel tidak valid."
echo
echo "Gunakan Client API key milik root administrator (bukan Application API key)."
echo "Key hanya dipakai sementara di proses ini dan tidak disimpan."
read -r -s -p "Root Admin Client API key: " ADMIN_TOKEN
echo
[[ -n "$ADMIN_TOKEN" ]] || die "API key kosong."

API="$PANEL_URL/api"
WORK="$(mktemp -d)"
trap 'unset ADMIN_TOKEN; rm -rf "$WORK"' EXIT

log "Memvalidasi akses Admin API..."
http="$(curl -sS -o "$WORK/version.json" -w '%{http_code}' --connect-timeout 10 --max-time 30 \
  -H "Authorization: Bearer $ADMIN_TOKEN" -H "Accept: application/json" "$API/admin/version")" || die "Panel tidak dapat dihubungi."
[[ "$http" == "200" ]] || die "Admin API menolak token (HTTP $http). Pastikan ini Client API key root administrator dan Admin API aktif."

list_eggs(){
  curl -fsS --connect-timeout 10 --max-time 30 \
    -H "Authorization: Bearer $ADMIN_TOKEN" -H "Accept: application/json" \
    "$API/application/eggs?per_page=100"
}
EGGS_JSON="$(list_eggs)" || die "Tidak bisa membaca daftar Egg. Token harus milik root administrator."
jq -e '.data | type == "array"' <<<"$EGGS_JSON" >/dev/null || die "Format daftar Egg dari Panel tidak dikenali."

import_egg(){
  local name="$1" path="$2" url="$3" response status egg_id
  log "Mengunduh $name dari repositori resmi Pterodactyl..."
  curl --proto '=https' --tlsv1.2 -fsSL --retry 3 --connect-timeout 10 --max-time 90 "$url" -o "$path"
  jq -e '.meta.version == "PTDL_v2" and (.name | type == "string")' "$path" >/dev/null || die "File Egg $name bukan JSON PTDL_v2 yang valid."

  egg_id="$(jq -r --arg n "$name" '.data[]?.attributes | select(.name == $n) | .id' <<<"$EGGS_JSON" | head -n1)"
  if [[ -n "$egg_id" ]]; then
    log "$name sudah ada (Egg ID $egg_id), dilewati agar tidak duplikat."
    return 0
  fi

  response="$(curl -fsS --connect-timeout 10 --max-time 90 -X POST "$API/admin/eggs/import" \
    -H "Authorization: Bearer $ADMIN_TOKEN" -H "Accept: application/json" \
    -F "import_file=@$path;type=application/json")" || {
      echo "[ERROR] Import $name gagal. Pastikan Client API key root admin memiliki izin Admin Eggs Create." >&2
      return 1
    }
  egg_id="$(jq -r '.attributes.id // .data.attributes.id // empty' <<<"$response")"
  [[ "$egg_id" =~ ^[0-9]+$ ]] || {
    echo "[ERROR] Panel tidak mengembalikan Egg ID untuk $name." >&2
    return 1
  }
  EGGS_JSON="$(jq -c --argjson id "$egg_id" --arg n "$name" '.data += [{"attributes":{"id":$id,"name":$n}}]' <<<"$EGGS_JSON")"
  log "$name berhasil diimpor. Egg ID: $egg_id"
}

import_egg "node.js generic" "$WORK/nodejs.json" \
  "https://raw.githubusercontent.com/pterodactyl/generic-eggs/main/nodejs/egg-node-js-generic.json"
import_egg "python generic" "$WORK/python.json" \
  "https://raw.githubusercontent.com/pterodactyl/generic-eggs/main/python/egg-python-generic.json"

unset ADMIN_TOKEN
log "Selesai. Egg Node.js dan Python tersedia di Admin → Eggs."
