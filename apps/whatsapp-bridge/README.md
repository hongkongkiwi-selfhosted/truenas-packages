# WhatsApp Bridge

Always-on WhatsApp bridge from
[`opnsense-os-whatsapp-bridge`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-whatsapp-bridge):
QR/pairing UI, REST + SSE API, webhooks and optional MCP.

- **Image:** `ghcr.io/hongkongkiwi-selfhosted/opnsense-os-whatsapp-bridge:latest`
- **Port:** `9510/tcp`
- **Data:** `${APPDATA:-/mnt/tank/apps/whatsapp-bridge}` → `/var/lib/whatsapp-bridge`

Open `http://<truenas>:9510/` to scan the QR code or request a pairing code.
The auto-generated API token is stored in `api-token` inside the data
directory (`docker exec whatsapp-bridge cat /var/lib/whatsapp-bridge/api-token`).

Useful `WHATSAPP_*` variables: `WHATSAPP_ALLOWED_CIDR`, `WHATSAPP_MCP_ENABLED`,
`WHATSAPP_WEBHOOK_URL`, `WHATSAPP_WEBHOOK_SECRET`, `WHATSAPP_LOG_LEVEL`. See
the package repository README for the full list.

> Unofficial client; automated use may violate WhatsApp/Meta Terms of Service.
