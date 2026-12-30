#!/usr/bin/env bash
set -Eeuo pipefail
echo "Kyamz Ptero Guard preview: uninstall hanya menghapus konfigurasi helper."
echo "Tidak menghapus Panel, Wings, Docker, database, atau data server."
read -r -p "Hapus konfigurasi Cloudflare lokal? ketik REMOVE: " confirm
if [[ "$confirm" == "REMOVE" ]]; then
  rm -f /etc/kyamz-ptero-guard/cloudflare.env
  rmdir /etc/kyamz-ptero-guard 2>/dev/null || true
  echo "Konfigurasi lokal dihapus."
else
  echo "Dibatalkan."
fi
