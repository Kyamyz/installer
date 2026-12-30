#!/usr/bin/env bash
set -Eeuo pipefail

PANEL_DIR="${PANEL_DIR:-/var/www/pterodactyl}"
PANEL_VERSION="2.0.0"
PANEL_DOMAIN=""
DB_NAME="panel"
DB_USER="pterodactyl"
DB_PASS=""
PHP_VERSION="8.3"

log(){ printf '\n[KYAMZ] %s\n' "$*"; }
die(){ printf '\n[ERROR] %s\n' "$*" >&2; exit 1; }
need_root(){ (( EUID == 0 )) || die "Jalankan installer sebagai root."; }
valid_domain(){ [[ "$1" =~ ^([A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,63}$ ]]; }

check_platform(){
  [[ -r /etc/os-release ]] || die "Tidak dapat membaca identitas OS."
  . /etc/os-release
  case "${ID:-}:${VERSION_ID:-}" in
    ubuntu:24.04) PHP_VERSION="8.3" ;;
    *) die "Panel 2.0 auto-installer saat ini hanya divalidasi untuk Ubuntu 24.04. OS: ${PRETTY_NAME:-unknown}. Modul lain menyusul setelah pengujian." ;;
  esac
  if [[ -f "$PANEL_DIR/artisan" ]]; then
    die "Panel sudah ada di $PANEL_DIR. Tidak akan menimpa instalasi yang ada."
  fi
}

install_packages(){
  log "Memasang dependency resmi Panel 2.0..."
  export DEBIAN_FRONTEND=noninteractive
  apt-get update
  apt-get install -y curl ca-certificates openssl tar unzip nginx mariadb-server redis-server \
    "php${PHP_VERSION}-cli" "php${PHP_VERSION}-common" "php${PHP_VERSION}-gd" \
    "php${PHP_VERSION}-mysql" "php${PHP_VERSION}-mbstring" "php${PHP_VERSION}-bcmath" \
    "php${PHP_VERSION}-xml" "php${PHP_VERSION}-fpm" "php${PHP_VERSION}-curl" \
    "php${PHP_VERSION}-zip" "php${PHP_VERSION}-intl" php-redis
  systemctl enable --now mariadb redis-server nginx "php${PHP_VERSION}-fpm"
  if ! command -v composer >/dev/null 2>&1; then
    curl -fsSL https://getcomposer.org/installer -o /tmp/composer-setup.php
    php /tmp/composer-setup.php --install-dir=/usr/local/bin --filename=composer
    rm -f /tmp/composer-setup.php
  fi
  composer --version >/dev/null
}

create_database(){
  if mariadb --protocol=socket -uroot -Nse "SELECT SCHEMA_NAME FROM INFORMATION_SCHEMA.SCHEMATA WHERE SCHEMA_NAME='$DB_NAME'" | grep -qx "$DB_NAME"; then
    die "Database '$DB_NAME' sudah ada. Installer tidak akan memakai atau menimpa database yang mungkin berisi data."
  fi
  if mariadb --protocol=socket -uroot -Nse "SELECT COUNT(*) FROM mysql.user WHERE User='$DB_USER' AND Host='127.0.0.1'" | grep -qv '^0$'; then
    die "User database '$DB_USER' sudah ada. Periksa instalasi lama sebelum melanjutkan."
  fi
  DB_PASS="$(openssl rand -hex 24)"
  mariadb --protocol=socket -uroot <<SQL
CREATE DATABASE $DB_NAME CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER '$DB_USER'@'127.0.0.1' IDENTIFIED BY '$DB_PASS';
CREATE USER '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASS';
GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'127.0.0.1';
GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'localhost';
FLUSH PRIVILEGES;
SQL
  MYSQL_PWD="$DB_PASS" mariadb --protocol=tcp -h 127.0.0.1 -u "$DB_USER" "$DB_NAME" -e "SELECT 1" >/dev/null \
    || die "User database dibuat tetapi tes koneksi TCP gagal."
}
download_panel(){
  log "Mengunduh Pterodactyl Panel v$PANEL_VERSION..."
  install -d -m 0755 "$PANEL_DIR"
  local archive
  archive="$(mktemp)"
  curl -fL --retry 3 --connect-timeout 10 \
    "https://github.com/pterodactyl/panel/releases/download/v${PANEL_VERSION}/panel.tar.gz" -o "$archive"
  tar -xzf "$archive" -C "$PANEL_DIR"
  rm -f "$archive"
  cd "$PANEL_DIR"
  cp .env.example .env
  chmod -R 755 storage bootstrap/cache
  COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --optimize-autoloader --no-interaction
  php artisan key:generate --force
}

configure_environment(){
  cd "$PANEL_DIR"
  log "Menulis konfigurasi Laravel secara non-interaktif..."
  # Password dibuat oleh openssl hex sehingga aman untuk assignment dotenv.
  APP_URL="https://$PANEL_DOMAIN" DB_PASS="$DB_PASS" DB_NAME="$DB_NAME" DB_USER="$DB_USER" php <<'PHP'
<?php
$file = '.env';
$env = file_get_contents($file);
$values = [
    'APP_ENV' => 'production',
    'APP_DEBUG' => 'false',
    'APP_URL' => getenv('APP_URL'),
    'DB_CONNECTION' => 'mysql',
    'DB_HOST' => '127.0.0.1',
    'DB_PORT' => '3306',
    'DB_DATABASE' => getenv('DB_NAME'),
    'DB_USERNAME' => getenv('DB_USER'),
    'DB_PASSWORD' => getenv('DB_PASS'),
    'CACHE_STORE' => 'redis',
    'CACHE_DRIVER' => 'redis',
    'SESSION_DRIVER' => 'redis',
    'QUEUE_CONNECTION' => 'redis',
    'REDIS_HOST' => '127.0.0.1',
    'REDIS_PASSWORD' => 'null',
    'REDIS_PORT' => '6379',
    'MAIL_MAILER' => 'log',
];
foreach ($values as $key => $value) {
    $line = $key . '=' . (string)$value;
    if (preg_match('/^' . preg_quote($key, '/') . '=.*/m', $env)) {
        $env = preg_replace('/^' . preg_quote($key, '/') . '=.*/m', $line, $env);
    } else {
        $env .= "\n" . $line;
    }
}
file_put_contents($file, rtrim($env) . "\n");
PHP
  chmod 0640 .env
  php artisan config:clear
  php artisan config:cache
}

setup_database(){
  cd "$PANEL_DIR"
  php artisan migrate --seed --force
}

setup_webserver(){
  local conf="/etc/nginx/sites-available/pterodactyl.conf"
  cat > "$conf" <<NGINX
server {
    listen 80;
    server_name $PANEL_DOMAIN;
    root $PANEL_DIR/public;
    index index.php;
    charset utf-8;
    client_max_body_size 100m;
    access_log /var/log/nginx/pterodactyl.access.log;
    error_log /var/log/nginx/pterodactyl.error.log;
    location / { try_files \$uri \$uri/ /index.php?\$query_string; }
    location ~ \.php$ {
        fastcgi_split_path_info ^(.+\.php)(/.+)$;
        fastcgi_pass unix:/run/php/php${PHP_VERSION}-fpm.sock;
        fastcgi_index index.php;
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
        fastcgi_param HTTP_PROXY "";
        fastcgi_intercept_errors off;
        fastcgi_buffer_size 16k;
        fastcgi_buffers 4 16k;
    }
    location ~ /\.ht { deny all; }
}
NGINX
  cat > "/etc/php/${PHP_VERSION}/fpm/conf.d/99-pterodactyl.ini" <<'PHPINI'
upload_max_filesize=100M
post_max_size=100M
max_execution_time=300
PHPINI
  ln -sfn "$conf" /etc/nginx/sites-enabled/pterodactyl.conf
  rm -f /etc/nginx/sites-enabled/default
  nginx -t
  systemctl reload nginx
}

setup_workers(){
  cat > /etc/cron.d/pterodactyl <<CRON
* * * * * www-data /usr/bin/php $PANEL_DIR/artisan schedule:run >> /dev/null 2>&1
CRON
  chmod 0644 /etc/cron.d/pterodactyl
  cat > /etc/systemd/system/pteroq.service <<SERVICE
[Unit]
Description=Pterodactyl Queue Worker
After=redis-server.service
[Service]
User=www-data
Group=www-data
Restart=always
ExecStart=/usr/bin/php $PANEL_DIR/artisan queue:work --queue=high,standard,low --sleep=3 --tries=3
StartLimitInterval=180
StartLimitBurst=30
RestartSec=5s
[Install]
WantedBy=multi-user.target
SERVICE
  chown -R www-data:www-data "$PANEL_DIR"
  systemctl daemon-reload
  systemctl enable --now pteroq.service
}

create_admin(){
  cd "$PANEL_DIR"
  log "Buat akun administrator pertama melalui perintah resmi Panel."
  echo "Isi email dan username yang diinginkan saat prompt muncul."
  PANEL_DIR="$PANEL_DIR" bash "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/admin-setup.sh"
}

main(){
  need_root
  check_platform
  read -r -p "Domain Panel (contoh panel.domain.tld): " PANEL_DOMAIN
  valid_domain "$PANEL_DOMAIN" || die "Format domain tidak valid."
  read -r -p "Lanjut install Pterodactyl Panel v$PANEL_VERSION pada $PANEL_DIR? [y/N] " confirm
  [[ "$confirm" =~ ^[Yy]$ ]] || exit 0
  install_packages
  create_database
  download_panel
  configure_environment
  setup_database
  setup_webserver
  setup_workers
  create_admin
  log "Panel selesai dipasang. DNS harus mengarah ke VPS/tunnel yang benar sebelum SSL diaktifkan."
  log "Panel URL: https://$PANEL_DOMAIN (pastikan DNS/proxy HTTPS sudah diarahkan ke VPS)."
}
main "$@"
