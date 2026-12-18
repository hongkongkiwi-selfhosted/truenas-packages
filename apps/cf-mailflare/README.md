# cf-mailflare

Self-hosted mail, calendar, Drive and booking service from
[`cf-mailflare`](https://github.com/hongkongkiwi-cloudflare/cf-mailflare).

- **Image:** `ghcr.io/coworkinc/mailflare:latest` (multi-arch)
- **Port:** `3000/tcp` (web/JMAP), optionally `25/tcp` (inbound SMTP)
- **Data:** `${APPDATA:-/mnt/tank/apps/cf-mailflare}` → `/data`

Set `APP_URL` to the public HTTPS origin. By default the built-in SMTP listener
is disabled (`SMTP_INBOUND_PORT=0`); to receive mail directly, publish port 25
and set `SMTP_INBOUND_PORT=25` plus `MAIL_HOSTNAME`. Alternatively keep MX on
Cloudflare and use the upstream Cloudflare Email Routing relay; set
`SMTP_INBOUND_PORT=0` and configure `INBOUND_WEBHOOK_SECRET`.

Set `SMTP_URL` for outbound mail, or the Cloudflare/Resend/SES variables.
`DATABASE_URL` is optional (SQLite under `/data` is the default). Migrations
run at startup. Keep `/data` backed up; it contains the database, uploads and
local backups.
