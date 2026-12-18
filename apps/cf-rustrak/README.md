# cf-rustrak

Self-hosted Sentry-compatible error tracking from
[`cf-rustrak`](https://github.com/hongkongkiwi-cloudflare/cf-rustrak).

- **Image:** `rustrak/rustrak-server:latest` (multi-arch)
- **Port:** `8080/tcp`
- **Data:** `${APPDATA:-/mnt/tank/apps/cf-rustrak}` → `/data` (SQLite, source maps)

Generate a session key and set `SESSION_SECRET_KEY` before exposing the app:

```sh
openssl rand -hex 32
```

`CREATE_SUPERUSER` accepts `email:password` and creates the first admin on
startup. Set `PUBLIC_URL` to the external HTTPS origin so SDK DSNs are usable.
For PostgreSQL, use `rustrak/rustrak-server:postgres` and set `DATABASE_URL`;
the single-server SQLite mode is the default here. Keep `/data` backed up.
