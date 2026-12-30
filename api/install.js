const bootstrap = "#!/usr/bin/env bash\nset -Eeuo pipefail\nBASE_URL=\"https://__REQUEST_HOST__\"\nWORK_DIR=\"$(mktemp -d \"${TMPDIR:-/tmp}/kyamz-ptero-guard.XXXXXX\")\"\ncleanup(){ rm -rf \"$WORK_DIR\"; }\ntrap cleanup EXIT INT TERM\nif (( EUID != 0 )); then\n  echo \"[KYAMZ] Jalankan sebagai root: sudo -i, lalu jalankan perintah installer.\" >&2\n  exit 1\nfi\ncommand -v curl >/dev/null 2>&1 || { echo \"[ERROR] curl wajib tersedia.\" >&2; exit 1; }\necho \"[KYAMZ] Mengambil CLI installer yang telah divalidasi...\"\ncurl --proto '=https' --tlsv1.2 -fsSL --retry 3 --connect-timeout 10 \"$BASE_URL/scripts/legacy-cli.sh\" -o \"$WORK_DIR/installer.sh\"\n[[ -s \"$WORK_DIR/installer.sh\" ]] || { echo \"[ERROR] Installer kosong.\" >&2; exit 1; }\nchmod 700 \"$WORK_DIR/installer.sh\"\nbash -n \"$WORK_DIR/installer.sh\"\necho \"[KYAMZ] Memulai installer NAT-compatible...\"\nbash \"$WORK_DIR/installer.sh\"\n";
module.exports = (req, res) => {
  const host = req.headers["x-forwarded-host"] || req.headers.host;
  if (!host || !/^[a-z0-9.-]+(?::[0-9]+)?$/i.test(host)) {
    return res.status(400).json({ error: "Invalid request host" });
  }
  const script = bootstrap.replace("__REQUEST_HOST__", host);
  res.setHeader("Content-Type", "text/x-shellscript; charset=utf-8");
  res.setHeader("Content-Disposition", 'inline; filename="kyamz-ptero-guard-install.sh"');
  res.setHeader("Cache-Control", "no-store");
  return res.status(200).send(script);
};
