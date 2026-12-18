# Gemini Web2API

Self-hosted Gemini web → OpenAI-compatible / native Gemini / MCP API server
from [`gemini-web2api-go`](https://github.com/hongkongkiwi-ai-lab/gemini-web2api-go)
(MIT; upstream `zexadev/gemini-web2api-go`).

- **Image:** `ghcr.io/hongkongkiwi-ai-lab/gemini-web2api-go:latest`
- **Port:** `8083/tcp`
- **Data:** `${APPDATA:-/mnt/tank/apps/gemini-web2api}` → `/data` (`gemini.db`)

The image runs as UID 65532 (distroless nonroot), so create the data directory
and give it ownership:

```sh
mkdir -p /mnt/tank/apps/gemini-web2api
chown -R 65532:65532 /mnt/tank/apps/gemini-web2api
```

Set `ADMIN_TOKEN` to a strong token (the app has an admin panel at
`http://<truenas>:8083/admin`). The `/v1/*` API key is auto-generated on first
boot and can be rotated in the panel; set `API_KEY` as an environment variable
to lock it, or add a `cookie_file`/cookie pool in the panel for signed-in
models. OpenAI clients use `http://<truenas>:8083/v1`; Anthropic-compatible
clients use the same base URL with `/v1/messages`.

Settings, cookie pool, proxy pool and stats are persisted in `gemini.db`. SQLite
is the default; set `SQL_DSN` to a MySQL/PostgreSQL URL for a shared database.

> Unofficial client for gemini.google.com; automated use may be subject to
> Google's terms. No Google API key is required.
