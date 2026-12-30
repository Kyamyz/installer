# Kyamz Ptero Guard

Installer Bash modular untuk Pterodactyl Panel 2.0, Wings, VPS NAT, Cloudflare DNS, dan fondasi Telegram Protection Bot.

> **Status: preview / belum production-ready.** Panel installer tersedia untuk Ubuntu 24.04 saja dan membutuhkan konfigurasi interaktif. Wings installer menguji Docker tetapi konfigurasi node tetap harus diambil dari Panel. Uji pada VPS cadangan terlebih dahulu.

## Fitur yang tersedia

- Menu interaktif.
- Deteksi OS, resource, IPv4 lokal/publik, dan indikasi NAT.
- Instalasi Pterodactyl Panel v2.0.0 pada Ubuntu 24.04.
- Membuat database dan password database acak.
- Menjalankan konfigurasi environment, migrasi, queue worker, scheduler, Nginx, dan pembuatan akun admin melalui perintah resmi Panel.
- Instalasi Docker dan Wings v1.13.4 untuk OS yang didukung.
- Cloudflare API untuk memilih Zone dan membuat/memperbarui DNS A record.
- Kontrak keamanan Telegram bot dan model hak akses Owner/Admin.

## Jalankan melalui Vercel API

Repository ini dapat di-deploy sebagai API-only project di Vercel. Tidak ada dashboard atau frontend.

Setelah project terhubung ke Vercel, endpoint tersedia:
- `/` — metadata API dalam JSON.
- `/install` — mengembalikan bootstrap Bash sebagai teks.
- `/api/version` — versi installer.
- `/api/status` — status API.
- `/api/releases` — daftar rilis.
- `/scripts/*` — file Bash publik yang diambil bootstrap.

Jalankan dari VPS setelah domain Vercel/custom domain aktif:

```bash
sudo -i
bash <(curl -fsSL https://installer.kyamz.my.id/install)
```

Endpoint `/install` otomatis menggunakan hostname tempat endpoint itu dipanggil, sehingga dapat diuji melalui domain `*.vercel.app` sebelum custom domain dipasang. Bootstrap mengunduh modul ke direktori sementara, menjalankan installer, lalu membersihkan file sementara saat selesai.

**Keamanan:** endpoint dan script installer bersifat publik. Periksa script sebelum menjalankannya karena installer memerlukan akses root dan memasang paket serta mengubah konfigurasi VPS. Jangan menaruh token Cloudflare, password, atau API secret di repository/API publik.

## Deploy

1. Import repository `Kyamyz/installer` ke Vercel.
2. Framework preset: Other.
3. Root Directory: repository root.
4. Build command: kosongkan / override build tidak diperlukan.
5. Deploy, lalu tambahkan custom domain `installer.kyamz.my.id` pada project Vercel.

Project ini menggunakan Vercel Functions untuk endpoint JSON/Bash dan folder `public/scripts` untuk distribusi modul statis.

## Platform

| Modul | OS |
|---|---|
| Menu dan deteksi VPS | Ubuntu 22.04/24.04, Debian 12/13 |
| Panel 2.0 installer | Ubuntu 24.04 (validasi awal) |
| Wings installer | Ubuntu 22.04/24.04, Debian 12/13 |

Panel 2.0 memerlukan PHP 8.3/8.4, MariaDB 10.11/11 atau MySQL 8/9, Redis, web server, dan Composer 2. Periksa dokumentasi resmi sebelum instalasi.

## Cloudflare

Buat API Token terpisah dengan permission minimal:
- Zone: Read
- DNS: Edit

Batasi token ke zone yang digunakan. Jangan gunakan Global API Key. Token disimpan di `/etc/kyamz-ptero-guard/cloudflare.env` dengan permission `0600`.

Cloudflare proxy standar hanya untuk protokol/port HTTP(S) yang didukung. Proxy DNS biasa tidak meneruskan koneksi Wings/SFTP TCP arbitrary. NAT tetap membutuhkan port mapping provider atau Cloudflare Tunnel untuk layanan HTTP yang didukung.

## NAT dan Wings

Deteksi NAT hanya indikatif. Private/CGNAT address atau container virtualization bukan bukti bahwa provider menyediakan port forwarding. Wings memerlukan Docker yang berfungsi pada kernel VPS. OpenVZ/LXC sering tidak mendukung Docker; installer meminta konfirmasi provider sebelum melanjutkan.

Setelah Wings terpasang, buat Node di Panel dan jalankan perintah Auto-Deploy dari tab Configuration. Wings tidak dijalankan sebelum `/etc/pterodactyl/config.yml` tersedia.

## Admin dan keamanan bot

Akun administrator dibuat otomatis melalui opsi resmi `php artisan p:user:make`. Default email `admin@elaina.cloud` dan username `elainaadmin` dapat diubah saat prompt; password sementara dibuat acak dan ditampilkan sekali. Database target harus baru agar akun pertama dapat menjadi User ID 1. Setelah login, segera ganti password.

Telegram bot belum dirilis. Rancangan akses:
- Telegram Owner ID dipetakan secara eksplisit ke Panel user ID 1.
- Panel user ID 1 tidak boleh dihapus, diubah, atau diturunkan haknya melalui bot.
- Admin bot lain hanya boleh membuat user/server dan mengakses resource yang diizinkan.
- Semua izin harus diperiksa di backend, bukan hanya menyembunyikan tombol.
- Panel Application API token disimpan hanya di VPS dan tidak pernah dikirim ke Telegram.
- Semua tindakan dicatat dalam audit log.

## Catatan penting

- Backup database dan file sebelum menjalankan installer di server yang sudah dipakai.
- Script tidak mengubah instalasi Panel yang sudah ada.
- SSL/Cloudflare Tunnel dan pembuatan node Wings masih perlu konfigurasi lanjutan.
- Monitoring lokal tidak dapat menghentikan serangan volumetrik yang memenuhi uplink; mitigasi upstream dari provider diperlukan.
