# McpMux

Self-hosted headless MCP gateway (`mcpmuxd`) with Streamable HTTP, upstream OAuth 2.1, per-space tool routing, usage tracking, and an opt-in web management console from [`hongkongkiwi-ai-lab/mcpmux`](https://github.com/hongkongkiwi-ai-lab/mcpmux).

The container image bundles `mcpmuxd`, the `mcpmux` CLI, Node.js 22 (`node`/`npm`/`npx`), Python 3, and `uv`/`uvx` so both remote HTTP/OAuth MCP servers and local `stdio` MCP servers run inside the container.

- **Image:** `ghcr.io/hongkongkiwi-ai-lab/mcpmux:latest`
- **Ports:** `45818/tcp` (MCP Streamable HTTP gateway), `45820/tcp` (opt-in management console)
- **Data:** `${APPDATA:-/mnt/tank/apps/mcpmux}` -> `/data` (SQLite database, encrypted `keys/master.key`, caches, and optional `admin.token`)
- **OPNsense plugin:** [`opnsense-os-mcpmux`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-mcpmux)

## Setup

The container runs as UID/GID `10001`, so make the data directory writable:

```sh
mkdir -p /mnt/tank/apps/mcpmux
chown -R 10001:10001 /mnt/tank/apps/mcpmux
```

Generate a strong administrator token (at least 32 printable ASCII characters) to enable the web console on port `45820`:

```sh
openssl rand -hex 32
```

Set the environment variables in TrueNAS SCALE:

- `MCPMUX_ADMIN_TOKEN` — the 32+ character token for the web console (leave empty to keep the console disabled).
- `MCPMUX_ADMIN_ORIGIN` — exact origin you use to reach the console, e.g. `http://truenas.local:45820`, `http://192.168.1.10:45820`, or `https://mcp-admin.example.com`. Plain HTTP is accepted for loopback and LAN/private addresses; public domains require HTTPS.
- `MCPMUX_PUBLIC_BASE_URL` — optional external base URL advertised in MCP / OAuth metadata (e.g. `https://mcp.example.com` behind a reverse proxy, Tailscale Serve, or Cloudflare Tunnel).
- `MCPMUX_WEB_CALLBACK` — set to `1` if you want upstream OAuth callbacks handled through `${MCPMUX_ADMIN_ORIGIN}/oauth2redirect`.

## CLI & Verification

Check gateway health:

```sh
curl -fsS http://truenas:45818/health
```

Run `mcpmux` CLI commands against the running daemon:

```sh
docker exec mcpmux mcpmux status
docker exec mcpmux mcpmux servers list
```

## Security notes

- Keep `/data/keys/master.key` backed up alongside `/data/mcpmux.db` — credentials stored in SQLite are encrypted with this key.
- Never publish port `45820` directly to the public Internet without HTTPS and network access controls (LAN, VPN/Tailscale, or reverse proxy auth).
