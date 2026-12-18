# RustDesk Server

Self-hosted RustDesk ID/rendezvous (`hbbs`) and relay (`hbbr`) from
[`opnsense-os-rustdesk-server`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-rustdesk-server),
using the upstream image.

- **Image:** `rustdesk/rustdesk-server:1.1.16` (multi-arch)
- **Ports:** `21115/tcp`, `21116/tcp+udp`, `21117/tcp`, `21118/tcp`, `21119/tcp`
- **Data:** `${APPDATA:-/mnt/tank/apps/rustdesk-server}` → `/root`

Set `RUSTDESK_RELAY_HOST` to the address clients use to reach `hbbr` (hostname
or IP; default `truenas.local`). The server keypair (`id_ed25519*`) and SQLite
database live in the data directory; check the container logs for the public
key, or read `id_ed25519.pub` there. Download the key from the data directory
to configure clients, or use it for the Base64 client import string.

Open the listed TCP and UDP ports in your router/firewall (including forward
UDP 21116 and TCP 21115-21119 if clients are remote).
