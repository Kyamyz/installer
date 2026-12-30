# KYAMZ PTERO GUARD

API-only distribution and modular Bash installer for Pterodactyl Panel 2.x, Wings, NAT VPS detection, and Cloudflare utilities.

> **Status: preview (0.4.0).** Panel environment configuration is now written non-interactively with explicit database host, Redis cache/session/queue settings, and log-based mail configuration. The installer still does not create the Panel Application API key, Location, Node, allocations, or import Eggs automatically. Wings still requires a Node configuration before it can become healthy. Do not treat this preview as the fully automatic installer yet.

## Run

```bash
sudo -i
bash <(curl -fsSL https://installer.kyamzz.my.id/install)
```

The `/install` endpoint returns a Bash bootstrap which downloads the modular scripts from this deployment and starts the menu. It does not install a web dashboard.

## 0.4.0 changes\n\n- Replaced interactive Laravel environment setup with deterministic `.env` configuration.\n- Explicitly configures `DB_HOST=127.0.0.1`, Redis cache/session/queue, and mail logging.\n- Keeps the generated database password in the Panel `.env` and does not send it to Vercel.\n- This does not yet create an Application API key or configure a Wings Node.\n\n## Current modules

- OS, CPU, memory, disk, local/public IPv4, and indicative NAT detection.
- Pterodactyl Panel 2.0.0 installation for Ubuntu 24.04 (currently interactive).
- MariaDB database creation with a random password.
- Nginx, PHP-FPM, Redis, Composer, queue worker, and scheduler setup.
- Wings 1.13.4 binary and Docker installation; Node configuration is not automated yet.
- Cloudflare DNS helper.
- API-only Vercel endpoints.

## Automatic NAT installer migration

The previously supplied `installer-review.sh` was a CLI client for a separate generator endpoint at `pterodactyl-installer-navy.vercel.app`. It sends its configuration payload—including the admin password and Cloudflare Tunnel token—to that endpoint, then executes the generated Bash script.

That external generator's source/backend is not present in this repository. For safety, the old client is **not** wired into this public installer: its data handling, current availability, and ownership cannot be verified from this repository. Do not send production credentials to an unverified endpoint.

To complete the migration faithfully, the source repository or Vercel project for that generator backend is required. Once its logic is available, the generator can be moved into this repository and changed to keep secrets on the VPS. The target automated flow is Panel + Wings, first admin ID 1, Application API token stored locally with mode 0600, automatic Location/Node/allocations 3000–5000, and Node.js/Python Egg import.

## NAT requirements

A private interface address does not itself prove that public forwarding exists. The Boxd machine page exposes ports through its Ports feature; map the required public ports to the matching internal ports and verify them externally. Wings API, SFTP, and game allocations need working inbound mappings. A DNS record alone does not open ports.

## Security and existing installations

- Run on a clean test VPS first.
- Back up existing Panel data before any migration.
- The installer refuses to overwrite an existing Panel directory/database.
- Never commit passwords, API tokens, or Cloudflare secrets.
- Store runtime secrets on the VPS with restrictive permissions (0600).
- Do not expose a Panel Application API token in browser code, public API responses, or Telegram messages.

## Deploy

Import `Kyamyz/installer` into Vercel with the repository root as the project root. No frontend build is required. Attach the custom domain after deployment.
