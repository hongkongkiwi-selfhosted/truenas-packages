# truenas-packages

TrueNAS SCALE package catalog for
[`hongkongkiwi-selfhosted`](https://github.com/hongkongkiwi-selfhosted).

Each app under `apps/` is a ready-to-paste Docker Compose definition plus
notes. Every entry in [`manifest.json`](manifest.json) has a matching
`apps/<id>/compose.yaml` and `apps/<id>/README.md`.

Part of the self-hosted collection:

- [Organization profile](https://github.com/hongkongkiwi-selfhosted)
- [opnsense-packages](https://github.com/hongkongkiwi-selfhosted/opnsense-packages) — FreeBSD `.pkg` repository for OPNsense plugins
- [ci-workflows](https://github.com/hongkongkiwi-selfhosted/ci-workflows) — reusable GitHub Actions
- [opnsense-plugin-template](https://github.com/hongkongkiwi-selfhosted/opnsense-plugin-template) — plugin scaffold

## Apps

| App | Image | Default ports | Notes |
| --- | --- | --- | --- |
| [authmonkey](apps/authmonkey/README.md) | `ghcr.io/hongkongkiwi-selfhosted/opnsense-os-authmonkey:latest` | 7272/tcp | Set `AUTHMONKEY_PUBLIC_URL` (and optionally `authmonkey.toml`) |
| [whatsapp-bridge](apps/whatsapp-bridge/README.md) | `ghcr.io/hongkongkiwi-selfhosted/opnsense-os-whatsapp-bridge:latest` | 9510/tcp | Link device via QR on the web UI |
| [wechat-bridge](apps/wechat-bridge/README.md) | `ghcr.io/hongkongkiwi-selfhosted/opnsense-os-wechat-bridge:latest` | 9511/tcp | QR login via web UI / API |
| [cliproxyapi](apps/cliproxyapi/README.md) | `eceasy/cli-proxy-api:v8.1.31` | 8317/tcp, 8085/tcp | Create `config.yaml` first |
| [rustdesk-server](apps/rustdesk-server/README.md) | `rustdesk/rustdesk-server:1.1.16` | 21115-21119/tcp, 21116/udp | Runs `hbbs` + `hbbr`; set relay host |
| [rustpbx](apps/rustpbx/README.md) | `ghcr.io/restsend/rustpbx:latest` | host network (8080/tcp, 5060, RTP) | Copy `config.toml.example` and edit |
| [turn](apps/turn/README.md) | `coturn/coturn:latest` | 3478/tcp+udp, 5349/tcp+udp, 49160-49200/udp | Copy `turnserver.conf.example` and edit |
| [anisette-v3-server](apps/anisette-v3-server/README.md) | `dadoum/anisette-v3-server:latest` | 6969/tcp | No auth; LAN/VPN only |
| [codex-as-api](apps/codex-as-api/README.md) | `ghcr.io/hongkongkiwi-ai-lab/codex-as-api:latest` | 18080/tcp | Set `CODEX_AS_API_ADMIN_KEY`; device-code login |
| [gemini-web2api](apps/gemini-web2api/README.md) | `ghcr.io/hongkongkiwi-ai-lab/gemini-web2api-go:latest` | 8083/tcp | Set `ADMIN_TOKEN`; admin panel at `/admin` |
| [smartone-aon-bridge](apps/smartone-aon-bridge/README.md) | `ghcr.io/hongkongkiwi-selfhosted/opnsense-os-smartone-aon-bridge:latest` | 8765/tcp optional (MCP) | Mount `config.xml`; log in with CLI |
| [cf-openwarp](apps/cf-openwarp/README.md) | `ghcr.io/hongkongkiwi-cloudflare/cf-openwarp:latest` | 8080/tcp | Set `OPENWARP_MASTER_KEY`; back it up with `/data` |
| [cf-rustrak](apps/cf-rustrak/README.md) | `rustrak/rustrak-server:latest` | 8080/tcp | Set `SESSION_SECRET_KEY` and `PUBLIC_URL` |
| [mcpmux](apps/mcpmux/README.md) | `ghcr.io/hongkongkiwi-ai-lab/mcpmux:latest` | 45818/tcp, 45820/tcp | MCP gateway + optional web console (`MCPMUX_ADMIN_TOKEN`) |

## Apple Container (macOS 26+)

Every catalog app has an Apple Container recipe. From this repository:

```sh
chmod +x apple-container.sh
./apple-container.sh gemini-web2api
```

The script pulls the `linux/arm64` image, maps the same default ports, uses
`./data/<app>` for persistent data (`APPDATA` overrides the root), and creates
the container with the app's default environment. Set app-specific variables
first, for example:

```sh
ADMIN_TOKEN=... ./apple-container.sh gemini-web2api
SESSION_SECRET_KEY=$(openssl rand -hex 32) ./apple-container.sh cf-rustrak
OPENWARP_MASTER_KEY=$(openssl rand -base64 32) ./apple-container.sh cf-openwarp
```

`cliproxyapi`, `rustpbx` and `turn` need their config file created first; the
script prints the expected path and exits instead of starting a broken app.
Apple Container has no Compose implementation, so multi-service upstream apps
(`rustdesk-server` runs two containers; `rustpbx` uses host networking in
Compose) are represented by the closest single-host recipe and may need port or
config adjustments for your environment.

## Installing on TrueNAS SCALE

TrueNAS SCALE runs Linux containers. TrueNAS CORE (FreeBSD) is legacy and is
not targeted by this catalog.

1. Create a dataset or directories for app data, for example
   `/mnt/tank/apps/<app-id>` (replace `tank` with your pool).
2. For apps that need a config file, create it first (`apps/<id>/README.md`
   lists the exact path and example).
3. Open **Apps** in TrueNAS SCALE and install a **Custom App** using the
   compose file from `apps/<id>/compose.yaml`.
4. Adjust `${APPDATA:-/mnt/tank/apps/<app-id>}` fallbacks and environment
   variables in the YAML to match your pool and hostnames.

The compose files use `${APPDATA:-/mnt/tank/apps/<id>}` so a default `tank`
pool works out of the box; change the fallback (or set `APPDATA`) to your own
pool/dataset path.

## Images

- **Our daemons** (`authmonkey`, `whatsapp-bridge`, `wechat-bridge`) are built
  from the source repositories and pushed to GHCR by `.github/workflows/docker.yml`
  on each repo via [`ci-workflows`](https://github.com/hongkongkiwi-selfhosted/ci-workflows).
  Their CI now publishes both `linux/amd64` and `linux/arm64`, so Apple Container
  can pull them directly.
- **AI-lab servers** (`codex-as-api`, `gemini-web2api`, `mcpmux`) use images built from
  the [`hongkongkiwi-ai-lab`](https://github.com/hongkongkiwi-ai-lab) repositories.
- **Upstream projects** (`cliproxyapi`, `rustdesk-server`, `rustpbx`, `turn`,
  `anisette-v3-server`) use the upstream project's official image with the
  OPNsense packaging repo kept as the documentation/package reference.

Newly published GHCR packages default to private in GitHub; if a pull fails
with `unauthorized`, open the package settings in the owning org
(`hongkongkiwi-selfhosted` or `hongkongkiwi-ai-lab`) and change visibility to
**public** once.

Not in this catalog:

- **OPNsense-native plugins** that manage FreeBSD PF/configd or router-only
  subsystems cannot run as generic Linux containers: `opnsense-os-stealth-tunnels`,
  `opnsense-os-proxycheap`, `opnsense-os-routerchat`, `opnsense-os-huawei-fibre-modem`.
- `opnsense-os-unifi-frontend` is an OPNsense GUI frontend for an existing UniFi
  controller; only its standalone MCP/core binaries are potentially useful.
- **Cloudflare-native** apps stay on Cloudflare: `cf-mailflare` uses Workers + Email Routing/D1/R2 (upstream Dockerfile is only an optional self-host path), while `cf-secretemailalias`, `cf-itsaplan`,
  `cf-donetick`, `cf-pulumi-flare`, `cf-terraform-flare`, `cf-hongkong-environment`,
  `cf-osv-mcp`, `cf-pr-reviewer`, `cf-slapdrop`, `cf-nodewarden`,
  `cf-ip-security-analyzer`) stay on Workers. `cf-meet-bot` has a Cloudflare
  Container capture worker, not a standalone app image.

## Validation

`.github/workflows/validate.yml` checks `manifest.json`, ensures every app has
a compose file and README, and runs `docker compose config` on every compose
file.

## License

BSD-2-Clause. See [LICENSE](LICENSE).
