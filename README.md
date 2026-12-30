# KYAMZ PTERO GUARD

API-only distribution and modular Bash installer for Pterodactyl Panel 2.x, Wings, NAT VPS detection, and Cloudflare utilities.

> **Status: preview (0.6.0).** Includes Panel/Wings setup, Application API Node provisioning, and optional automatic import of the official generic Node.js and Python Eggs. NAT port mappings and Panel-to-Wings connectivity still require provider-side configuration and external verification.

## Run

```bash
sudo -i
bash <(curl -fsSL https://installer.kyamzz.my.id/install)
```

The `/install` endpoint returns a Bash bootstrap which downloads the modular scripts from this deployment and starts the menu. It does not install a web dashboard.

## 0.6.0 changes

- Adds automatic import of the official generic Node.js and Python Eggs after Node setup.
- Adds menu option 8 to import/retry Egg imports independently.
- Uses the Pterodactyl 2.0 Admin API Egg import endpoint with multipart `import_file`.
- Validates downloaded Egg JSON as `PTDL_v2`.
- Skips Eggs with matching names to avoid duplicate imports.
- Requires a root administrator's **Client API key** for Admin API access; Application API keys are not accepted by the Admin API.
- Egg API key is read silently and not persisted.

## 0.5.0 changes

- Added menu option 7 for Location + Node + allocation creation using the Panel Application API.
- Fetches the node configuration from the Panel API and writes `/etc/pterodactyl/config.yml` with mode 0600.
- Starts Wings after configuration is written.
- Supports allocation IP on the private interface and an optional public alias for NAT display.
- Splits large allocation ranges into API-safe chunks.
- The token is read silently and is not persisted.

## 0.4.0 changes

- Replaced interactive Laravel environment setup with deterministic `.env` configuration.
- Explicitly configures `DB_HOST=127.0.0.1`, Redis cache/session/queue, and mail logging.
- Keeps the generated database password in the Panel `.env` and does not send it to Vercel.

## Current modules

- OS, CPU, memory, disk, local/public IPv4, and indicative NAT detection.
- Pterodactyl Panel 2.0 installation for supported Ubuntu/Debian releases.
- MariaDB, Nginx, PHP-FPM, Redis, Composer, queue worker, and scheduler setup.
- Wings binary and Docker installation.
- Application API Location, Node, allocation, and Wings configuration workflow.
- Admin API import of official generic Node.js and Python Eggs.
- Cloudflare DNS helper.
- API-only Vercel endpoints.

## Egg import requirements

The Egg importer uses:

- `POST /api/admin/eggs/import` with multipart field `import_file`.
- A root administrator's Client API key. An Application API key will be rejected by the Admin API.
- Read access to Application Eggs to check for existing Egg names.
- The official `pterodactyl/generic-eggs` repository as the source for JSON files.

Eggs are imported as standalone Eggs in Panel 2.0; no legacy Nest is created. The importer currently skips matching Egg names rather than overwriting existing Egg definitions.

## NAT requirements

A private interface address does not itself prove that public forwarding exists. The Boxd machine page exposes ports through its Ports feature; map the required public ports to the matching internal ports and verify them externally. Wings API, SFTP, and game allocations need working inbound mappings. A DNS record or allocation alias alone does not open ports.

## Automatic NAT installer migration

The previously supplied `installer-review.sh` was a CLI client for a separate generator endpoint at `pterodactyl-installer-navy.vercel.app`. It sends its configuration payload—including the admin password and Cloudflare Tunnel token—to that endpoint, then executes the generated Bash script.

That external generator's source/backend is not present in this repository. For safety, the old client is not wired into this public installer: its data handling, current availability, and ownership cannot be verified from this repository.

## Security and existing installations

- Run on a clean test VPS first.
- Back up existing Panel data before any migration.
- Never commit passwords, API tokens, or Cloudflare secrets.
- Store runtime secrets on the VPS with restrictive permissions.
- Do not expose Panel API tokens in browser code, public API responses, or Telegram messages.

## Deploy

Import `Kyamyz/installer` into Vercel with the repository root as the project root. No frontend build is required. Attach the custom domain after deployment.
