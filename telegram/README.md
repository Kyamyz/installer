# Telegram Protection Bot (planned)

This directory will contain the bot and its server-side authorization layer. No bot token or Panel API token belongs in source control.

## Identity model

- Telegram Owner ID is configured independently from Panel user ID.
- During setup, the owner must explicitly confirm that the mapped Panel account is the protected Panel user ID 1.
- Panel user ID 1 is immutable through bot actions: no delete, email change, password reset, role downgrade, or ownership transfer.
- Other bot admins are limited to create-user/create-server operations and explicitly permitted resources.
- All authorization is enforced in the backend for every command and callback, not by hiding menu buttons.

## Secret handling

- Keep the Panel Application API token on the VPS only, readable by the dedicated bot service account.
- Never return API tokens, bot tokens, passwords, or full environment files in Telegram messages or logs.
- Prefer a dedicated API token with only necessary permissions. Rotate it if exposed.
- Store bot configuration outside the Git repository with restrictive filesystem permissions.

## Audit and monitoring

- Record actor Telegram ID, action, target ID, timestamp, result, and request correlation ID.
- Do not log credentials, full authorization headers, or sensitive server environment values.
- Automated suspension must require sustained resource thresholds, cooldowns, and an owner alert; a brief CPU spike is not sufficient.
- Security monitoring is not a guarantee against volumetric DDoS. Upstream provider mitigation is required for traffic exceeding the VPS link.
