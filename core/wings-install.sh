#!/usr/bin/env bash
set -Eeuo pipefail
WINGS_VERSION="1.13.4"
CONFIG_DIR="/etc/pterodactyl"
log(){ printf '\n[KYAMZ] %s\n' "$*"; }
die(){ echo "[ERROR] $*" >&2; exit 1; }
(( EUID == 0 )) || die "Jalankan sebagai root."
[[ -r /etc/os-release ]] || die "OS tidak dikenal."
. /etc/os-release
case "${ID:-}:${VERSION_ID:-}" in
  ubuntu:22.04|ubuntu:24.04|debian:12|debian:13) ;;
  *) die "OS belum didukung resmi oleh modul Wings: ${PRETTY_NAME:-unknown}" ;;
esac
virt="$(systemd-detect-virt 2>/dev/null || echo none)"
case "$virt" in
  openvz|lxc|virtuozzo)
    echo "PERINGATAN: virtualisasi $virt sering tidak mendukung Docker/Wings."
    read -r -p "Provider sudah memastikan Docker-in-container didukung? ketik YES: " ok
    [[ "$ok" == "YES" ]] || die "Dibatalkan untuk mencegah instalasi yang tidak kompatibel."
    ;;
esac
arch="$(uname -m)"
case "$arch" in
  x86_64|amd64) asset="amd64" ;;
  aarch64|arm64) asset="arm64" ;;
  *) die "Arsitektur tidak didukung: $arch" ;;
esac
if [[ -f "$CONFIG_DIR/config.yml" ]]; then
  die "$CONFIG_DIR/config.yml sudah ada. Tidak akan menimpa konfigurasi Wings."
fi
log "Memasang Docker Engine dari paket distro..."
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y docker.io curl ca-certificates
systemctl enable --now docker
docker info >/dev/null 2>&1 || die "Docker tidak dapat berjalan. Periksa dukungan kernel/cgroup dari provider."
install -d -m 0755 "$CONFIG_DIR"
tmp="$(mktemp)"
curl -fL --retry 3 --connect-timeout 10 \
  "https://github.com/pterodactyl/wings/releases/download/v${WINGS_VERSION}/wings_linux_${asset}" -o "$tmp"
install -m 0755 "$tmp" /usr/local/bin/wings
rm -f "$tmp"
cat > /etc/systemd/system/wings.service <<'SERVICE'
[Unit]
Description=Pterodactyl Wings Daemon
After=docker.service
Requires=docker.service
PartOf=docker.service
[Service]
User=root
WorkingDirectory=/etc/pterodactyl
LimitNOFILE=4096
PIDFile=/var/run/wings/daemon.pid
ExecStart=/usr/local/bin/wings
Restart=on-failure
StartLimitInterval=180
StartLimitBurst=30
RestartSec=5s
[Install]
WantedBy=multi-user.target
SERVICE
systemctl daemon-reload
echo
echo "Wings binary v$WINGS_VERSION terpasang."
echo "Langkah berikutnya:"
echo "1. Buat Node di Panel > Admin > Nodes."
echo "2. Salin perintah Auto-Deploy dari tab Configuration."
echo "3. Jalankan perintah tersebut pada VPS ini untuk membuat $CONFIG_DIR/config.yml."
echo "4. Setelah config.yml tersedia, jalankan: systemctl enable --now wings"
echo "Catatan NAT: port mapping provider tetap diperlukan untuk koneksi masuk. DNS record tidak membuat port terbuka."
