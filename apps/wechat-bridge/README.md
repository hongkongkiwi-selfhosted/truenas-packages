# WeChat Bridge

Always-on WeChat (iLink Bot API) bridge from
[`opnsense-os-wechat-bridge`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-wechat-bridge):
QR login, REST + SSE API, signed webhooks and optional MCP.

- **Image:** `ghcr.io/hongkongkiwi-selfhosted/opnsense-os-wechat-bridge:latest`
- **Port:** `9511/tcp`
- **Data:** `${APPDATA:-/mnt/tank/apps/wechat-bridge}` → `/var/lib/wechat-bridge`

Open `http://<truenas>:9511/` to log in via QR. The API token is generated in
`api-token` inside the data directory.

Useful `WECHAT_*` variables: `WECHAT_ALLOWED_CIDR`, `WECHAT_MCP_ENABLED`,
`WECHAT_WEBHOOK_URL`, `WECHAT_WEBHOOK_SECRET`, `WECHAT_LOG_LEVEL`. See the
package repository README for the full list.
