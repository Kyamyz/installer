#!/usr/bin/env bash
set -Eeuo pipefail
PANEL_DIR="${PANEL_DIR:-/var/www/pterodactyl}"
die(){ echo "[ERROR] $*" >&2; exit 1; }
(( EUID == 0 )) || die "Jalankan sebagai root."
[[ -f "$PANEL_DIR/artisan" ]] || die "Pterodactyl Panel tidak ditemukan."
cd "$PANEL_DIR"

echo "Membuat administrator pertama pada instalasi Panel baru."
read -r -p "Email admin [admin@elaina.cloud]: " ADMIN_EMAIL
ADMIN_EMAIL="${ADMIN_EMAIL:-admin@elaina.cloud}"
read -r -p "Username admin [elainaadmin]: " ADMIN_USERNAME
ADMIN_USERNAME="${ADMIN_USERNAME:-elainaadmin}"
read -r -p "Nama depan [Elaina]: " ADMIN_FIRST
ADMIN_FIRST="${ADMIN_FIRST:-Elaina}"
read -r -p "Nama belakang [Admin]: " ADMIN_LAST
ADMIN_LAST="${ADMIN_LAST:-Admin}"
[[ "$ADMIN_EMAIL" =~ ^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$ ]] || die "Format email tidak valid."
[[ "$ADMIN_USERNAME" =~ ^[A-Za-z0-9_.-]{3,32}$ ]] || die "Username tidak valid."

ADMIN_PASS="$(openssl rand -hex 20)"
set +x
ADMIN_EMAIL="$ADMIN_EMAIL" php artisan p:user:make \
  --email="$ADMIN_EMAIL" \
  --username="$ADMIN_USERNAME" \
  --name-first="$ADMIN_FIRST" \
  --name-last="$ADMIN_LAST" \
  --password="$ADMIN_PASS" \
  --admin=1

USER_ID="$(ADMIN_EMAIL="$ADMIN_EMAIL" php -r 'require "vendor/autoload.php"; $app=require "bootstrap/app.php"; $kernel=$app->make(Illuminate\\Contracts\\Console\\Kernel::class); $kernel->bootstrap(); echo Pterodactyl\\Models\\User::query()->where("email", getenv("ADMIN_EMAIL"))->value("id") ?? "";' 2>/dev/null || true)"
if [[ "$USER_ID" != "1" ]]; then
  echo "PERINGATAN: akun dibuat, tetapi verifikasi ID 1 tidak berhasil (hasil: ${USER_ID:-unknown})."
  echo "Jangan aktifkan Owner bot sebelum memverifikasi Panel User ID 1 secara manual."
else
  echo "Terverifikasi: akun admin ini adalah Panel User ID 1."
fi
printf '\nADMIN EMAIL    : %s\n' "$ADMIN_EMAIL"
printf 'ADMIN USERNAME : %s\n' "$ADMIN_USERNAME"
printf 'TEMP PASSWORD  : %s\n' "$ADMIN_PASS"
echo
echo "Simpan password di password manager. Setelah login, segera ganti password."
echo "Password tidak disimpan ke file installer atau log."
