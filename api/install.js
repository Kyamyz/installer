const bootstrap = [
"#!/usr/bin/env bash",
"set -Eeuo pipefail",
"BASE_URL=\"https://__REQUEST_HOST__\"",
"WORK_DIR=\"$(mktemp -d \"${TMPDIR:-/tmp}/kyamz-ptero-guard.XXXXXX\")\"",
"cleanup(){ rm -rf \"$WORK_DIR\"; }",
"trap cleanup EXIT INT TERM",
"if (( EUID != 0 )); then",
"  echo \"[KYAMZ] Jalankan sebagai root. Contoh: sudo -i lalu jalankan installer.\" >&2",
"  exit 1",
"fi",
"command -v curl >/dev/null 2>&1 || { echo \"[ERROR] curl wajib tersedia.\" >&2; exit 1; }",
"echo \"[KYAMZ] Mengambil installer dari $BASE_URL ...\"",
"download(){",
"  local remote=\"$1\" target=\"$2\"",
"  curl --proto '=https' --tlsv1.2 -fsSL --retry 3 --connect-timeout 10 \"$BASE_URL/scripts/$remote\" -o \"$target\"",
"  [[ -s \"$target\" ]] || { echo \"[ERROR] File kosong: $remote\" >&2; exit 1; }",
"}",
"download \"install.sh\" \"$WORK_DIR/install.sh\"",
"mkdir -p \"$WORK_DIR/core\"",
"for module in admin-setup.sh cloudflare.sh nat-detect.sh panel-install.sh system-detect.sh wings-install.sh; do",
"  download \"core/$module\" \"$WORK_DIR/core/$module\"",
"done",
"chmod 700 \"$WORK_DIR/install.sh\" \"$WORK_DIR/core/\"*.sh",
"echo \"[KYAMZ] Berkas siap. Memulai installer...\"",
"bash \"$WORK_DIR/install.sh\""
].join("\n") + "\n";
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
