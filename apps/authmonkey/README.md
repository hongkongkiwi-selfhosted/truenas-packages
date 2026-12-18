# AuthMonkey

Self-hosted Rust identity provider from
[`opnsense-os-authmonkey`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-authmonkey):
forward-auth gate, OAuth 2.1/OIDC server and self-service portal with its own
SQLite database.

- **Image:** `ghcr.io/hongkongkiwi-selfhosted/opnsense-os-authmonkey:latest`
- **Port:** `7272/tcp`
- **Data:** `${APPDATA:-/mnt/tank/apps/authmonkey}` → `/var/lib/authmonkey`

Create the data directory and mount it. The SQLite database is stored there.
Optional advanced configuration (external login sources, SMTP, per-app
policies) goes in `authmonkey.toml` inside that same host directory — it is
loaded from the container working directory on start. Environment variables
win over the file; see the upstream README for `AUTHMONKEY_*` keys.

Set `AUTHMONKEY_PUBLIC_URL` to the externally reachable URL of the portal (no
path). For cookie sharing across subdomains also set `AUTHMONKEY_COOKIE_DOMAIN`.

Create a first admin user:

```sh
read -rs PW; printf '%s\n' "$PW" | docker exec -i authmonkey authmonkey user add admin
```

Add the app behind your reverse proxy (Caddy/Nginx/TrueNAS) as a forward-auth
target pointing at `http://<truenas>:7272/api/verify`.
