# codex-as-api

ChatGPT/Codex OAuth as an OpenAI-compatible and Anthropic-compatible API server
from [`codex-as-api`](https://github.com/hongkongkiwi-ai-lab/codex-as-api)
(Rust implementation; Apache-2.0).

- **Image:** `ghcr.io/hongkongkiwi-ai-lab/codex-as-api:latest`
- **Port:** `18080/tcp`
- **Data:** `${APPDATA:-/mnt/tank/apps/codex-as-api}` → `/data` (OAuth store `auth.json`)

The container runs as UID 10001, so make the data directory writable:

```sh
mkdir -p /mnt/tank/apps/codex-as-api
chown -R 10001:10001 /mnt/tank/apps/codex-as-api
```

Set `CODEX_AS_API_ADMIN_KEY` to a private random string. It protects the
`/auth/*` login endpoints and is independent of your OpenAI/Codex OAuth token.
Optionally set `CODEX_AS_API_MODEL` to pin a model.

Because the server is on the NAS rather than your laptop, use the device-code
login flow:

```sh
curl -sS -X POST http://<truenas>:18080/auth/login \
  -H "Authorization: Bearer $CODEX_AS_API_ADMIN_KEY" \
  -H 'Content-Type: application/json' -d '{"method":"device"}'
```

Open the returned `verification_url` (`https://auth.openai.com/codex/device`),
enter the `user_code`, then poll `GET /auth/login/<id>` with the same bearer
until `succeeded`. Point OpenAI-compatible clients at
`http://<truenas>:18080/v1` and Anthropic clients at
`http://<truenas>:18080` (check `GET /health` for readiness).

See the upstream README for all `CODEX_AS_API_*` environment variables and
Anthropic/OpenAI endpoint details.
