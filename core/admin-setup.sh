#!/usr/bin/env bash
set -Eeuo pipefail
PANEL_DIR="${PANEL_DIR:-/var/www/pterodactyl}"
if [[ ! -f "$PANEL_DIR/artisan" ]]; then
  echo "Pterodactyl Panel belum ditemukan di $PANEL_DIR."
  exit 1
fi
cat <<'NOTICE'
Admin bootstrap belum diaktifkan pada preview ini.
Sebelum fitur otomatis dirilis, modul harus:
- memastikan database baru/kosong sebelum membuat user ID 1;
- menolak mengubah atau menimpa akun yang sudah ada;
- membuat password acak sementara dan menampilkannya hanya sekali;
- memaksa rotasi password melalui alur resmi Panel (bukan mengklaim ada fitur force-change yang belum diverifikasi);
- tidak menyimpan password dalam file konfigurasi atau log.
NOTICE
exit 2
