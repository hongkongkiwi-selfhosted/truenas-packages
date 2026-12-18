# Anisette v3 Server

Self-hosted Anisette v3 server for SideStore, LiveContainer and AltServer from
[`opnsense-os-anisette-v3-server`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-anisette-v3-server),
using the upstream `dadoum/anisette-v3-server` image.

- **Image:** `dadoum/anisette-v3-server:latest` (multi-arch)
- **Port:** `6969/tcp`
- **Data:** `${APPDATA:-/mnt/tank/apps/anisette-v3-server}` → `/home/Alcoholic/.config/anisette-v3/lib`

The server downloads Apple libraries and provisions on first start, so it
needs outbound HTTPS. It has no authentication — keep it on the LAN/VPN, or
reverse-proxy it behind TLS and restrict access. Test with
`curl http://<truenas>:6969/v3/client_info`.

Point SideStore's Anisette server list at
`http://<truenas>:6969` (or your TLS reverse-proxy URL).
