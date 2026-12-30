const bootstrap = "#!/usr/bin/env bash\nset -Eeuo pipefail\nBASE_URL=\"https://__REQUEST_HOST__\"\nWORK_DIR=\"$(mktemp -d \"${TMPDIR:-/tmp}/kyamz-ptero-guard.XXXXXX\")\"\ncleanup(){ rm -rf \"$WORK_DIR\"; }\ntrap cleanup EXIT INT TERM\nif (( EUID != 0 )); then\n  echo \"[KYAMZ] Jalankan sebagai root: sudo -i, lalu jalankan installer.\" >&2\n  exit 1\nfi\ncommand -v curl >/dev/null 2>&1 || { echo \"[ERROR] curl wajib tersedia.\" >&2; exit 1; }\necho \"[KYAMZ] Mengambil modul installer KYAMZ PTERO GUARD...\"\ndownload(){ local remote=\"$1\" target=\"$2\"; curl --proto '=https' --tlsv1.2 -fsSL --retry 3 --connect-timeout 10 \"$BASE_URL/scripts/$remote\" -o \"$target\"; [[ -s \"$target\" ]] || { echo \"[ERROR] File kosong: $remote\" >&2; exit 1; }; }\ndownload \"install.sh\" \"$WORK_DIR/install.sh\"\nmkdir -p \"$WORK_DIR/core\"\nfor module in admin-setup.sh cloudflare.sh nat-detect.sh node-setup.sh egg-import.sh panel-install.sh system-detect.sh wings-install.sh; do download \"core/$module\" \"$WORK_DIR/core/$module\"; done\nchmod 700 \"$WORK_DIR/install.sh\" \"$WORK_DIR/core/\"*.sh\nbash -n \"$WORK_DIR/install.sh\"\necho \"[KYAMZ] Memulai menu installer preview...\"\nbash \"$WORK_DIR/install.sh\"\n";
module.exports = (req, res) => {
  const host = req.headers["x-forwarded-host"] || req.headers.host;
  if (!host || !/^[a-z0-9.-]+(?::[0-9]+)?$/i.test(host)) return res.status(400).json({ error: "Invalid request host" });
  res.setHeader("Content-Type", "text/x-shellscript; charset=utf-8");
  res.setHeader("Content-Disposition", 'inline; filename="kyamz-ptero-guard-install.sh"');
  res.setHeader("Cache-Control", "no-store");
  return res.status(200).send(bootstrap.replace("__REQUEST_HOST__", host));
};
