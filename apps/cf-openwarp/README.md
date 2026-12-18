# cf-openwarp

Self-hosted secrets manager from
[`cf-openwarp`](https://github.com/hongkongkiwi-cloudflare/cf-openwarp), the
native server variant of the Phase-inspired OpenWarp project.

- **Image:** `ghcr.io/hongkongkiwi-cloudflare/cf-openwarp:latest`
- **Port:** `8080/tcp`
- **Data:** `${APPDATA:-/mnt/tank/apps/cf-openwarp}` → `/data`

Generate a 32-byte master key before first start and keep it backed up with the
database. Losing it loses access to the encrypted vault:

```sh
mkdir -p /mnt/tank/apps/cf-openwarp
chown -R 10001:10001 /mnt/tank/apps/cf-openwarp
openssl rand -base64 32
```

Set `OPENWARP_MASTER_KEY` to that value. `OPENWARP_PUBLIC_URL` should be the
externally reachable HTTPS origin; it is used for links and OIDC redirects.
The default compose file uses the embedded SQLite database. Production TLS is
terminated by your reverse proxy; do not expose port 8080 directly to the
internet.

For PostgreSQL, Redis, multiple replicas or provider integrations, use the
upstream `docker-compose.yml` and configure `DATABASE_URL`/`REDIS_URL` and the
documented `OPENWARP_*` variables.
