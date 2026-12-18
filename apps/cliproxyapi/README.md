# CLIProxyAPI

AI API gateway from [`opnsense-os-cliproxyapi`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-cliproxyapi),
using the upstream project's image (`router-for-me/CLIProxyAPI`).

- **Image:** `eceasy/cli-proxy-api:v8.1.31` (multi-arch)
- **Ports:** `8317/tcp` (API), `8085/tcp` (management / OAuth helper; add other
  upstream callback ports if needed)
- **Data:** `${APPDATA:-/mnt/tank/apps/cliproxyapi}`

Before first start, create `config.yaml` in the data directory (Docker will
fail if the file is missing because it would create a directory):

```sh
mkdir -p /mnt/tank/apps/cliproxyapi
curl -fsSL -o /mnt/tank/apps/cliproxyapi/config.yaml \
  https://raw.githubusercontent.com/router-for-me/CLIProxyAPI/main/config.example.yaml
```

`auths/` stores provider OAuth tokens, `logs/` stores logs and `plugins/` is
optional. Edit `config.yaml` to set API keys, listen port and providers. Other
upstream callback ports (1455, 54545, 51121, 11451) can be added to `ports`
when those OAuth flows are used.
