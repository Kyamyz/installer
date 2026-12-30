# Kyamz Ptero Guard

A modular Bash installer and management toolkit for Pterodactyl Panel/Wings, NAT VPS environments, Cloudflare DNS, and a Telegram protection bot.

> **Development status: foundation / preview.** This repository is being built in stages. The current initial commit contains the installer shell, system/NAT detection, and a Cloudflare DNS helper. It does not yet install Pterodactyl Panel or Wings, create Panel accounts/API keys, or run the Telegram bot. Those features must be completed and tested before production use.

## Goals

- Independent installer implementation; the supplied NAT installer is used only as a compatibility reference.
- Detect OS, resources, public/private IPv4, and virtualization hints.
- Support NAT VPS setups without assuming that a detected public IP is directly reachable.
- Cloudflare API integration for DNS records, with secrets stored locally using restrictive permissions.
- Later: Pterodactyl Panel/Wings installation, secure first-admin bootstrap, API credential provisioning, Node.js/Python Eggs, and Telegram protection bot.
- Owner-only access to global administration and security controls; restricted bot admins can only create users/servers and access explicitly permitted resources.

## Quick start

Review the script before running it. On a supported Ubuntu/Debian VPS:

```bash
curl -fsSL https://raw.githubusercontent.com/Kyamyz/installer/main/install.sh -o install.sh
less install.sh
sudo bash install.sh
```

Or clone the repository and run `sudo bash install.sh`.

## Cloudflare token permissions

Use a dedicated API token with only the required permissions:
- Zone: Read
- DNS: Edit

Select only the zone(s) used by this installation. Do not use the Global API Key. The helper stores the token in `/etc/kyamz-ptero-guard/cloudflare.env` with mode `0600`; never paste it into Telegram or commit it.

Cloudflare's orange-cloud proxy is for supported HTTP(S) traffic. Wings SFTP and arbitrary TCP ports are not made proxy-compatible by creating an ordinary proxied DNS record. NAT deployments may need a provider port mapping or Cloudflare Tunnel for supported HTTP services.

## NAT notes

Detection is advisory. Private/CGNAT local addresses and container virtualization are signals, not proof of the provider's port mapping. Confirm the public-to-private port mapping with the VPS provider before exposing Wings. Never assume that a DNS record alone creates inbound connectivity.

## Security principles

- No hard-coded Panel or Telegram credentials.
- No API tokens in logs, command output, or repository files.
- Panel Application API token stays on the server; the Telegram bot must call a backend authorization layer.
- Panel User ID 1 is protected from deletion or privilege changes by bot actions.
- Telegram Owner ID is mapped explicitly; it is not assumed to equal Panel User ID 1.
- Every bot action must be authorized server-side and audited.
- Resource spikes require sustained thresholds and cooldowns before any automated suspension.

## Planned modules

```text
install.sh
uninstall.sh
core/
  system-detect.sh
  nat-detect.sh
  cloudflare.sh
  admin-setup.sh
  panel-install.sh
  wings-install.sh
telegram/
  bot.js
  permissions.js
  panel-api.js
security/
  firewall.sh
  monitor.js
monitoring/
  system.js
```

## License

MIT (pending final project licensing decision).
