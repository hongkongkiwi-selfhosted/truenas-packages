#!/usr/bin/env bash
# Run a TrueNAS catalog app with Apple Container (macOS 26+, Apple silicon).
# Usage: ./apple-container.sh <app-id>
# DATA_ROOT defaults to ./data; override with APPDATA=/path.
set -euo pipefail

app="${1:-}"
case "$app" in
  authmonkey|whatsapp-bridge|wechat-bridge|cliproxyapi|rustdesk-server|rustpbx|turn|anisette-v3-server|codex-as-api|gemini-web2api|cf-openwarp|cf-rustrak|smartone-aon-bridge|mcpmux) ;;
  *) echo "usage: $0 <authmonkey|whatsapp-bridge|wechat-bridge|cliproxyapi|rustdesk-server|rustpbx|turn|anisette-v3-server|codex-as-api|gemini-web2api|cf-openwarp|cf-rustrak|smartone-aon-bridge|mcpmux>" >&2; exit 2 ;;
esac
command -v container >/dev/null || { echo "Apple Container CLI not found (macOS 26+)" >&2; exit 1; }
arch="${APPLE_ARCH:-arm64}"
data_root="${APPDATA:-$PWD/data}"
mkdir -p "$data_root/$app"
data="$data_root/$app"

pull() {
  if [ "${PULL:-1}" = "1" ]; then container image pull --arch "$arch" "$1" >/dev/null; fi
}
run() {
  name="$1"; shift
  container delete --force "$name" >/dev/null 2>&1 || true
  container run --rm -d --name "$name" --arch "$arch" "$@"
}
case "$app" in
  authmonkey)
    img=ghcr.io/hongkongkiwi-selfhosted/opnsense-os-authmonkey:latest
    pull "$img"; run authmonkey -p 7272:7272 \
      -e AUTHMONKEY_LISTEN=0.0.0.0:7272 \
      -e AUTHMONKEY_PUBLIC_URL="${AUTHMONKEY_PUBLIC_URL:-http://localhost:7272}" \
      -e AUTHMONKEY_DATABASE=/var/lib/authmonkey/authmonkey.db \
      -v "$data:/var/lib/authmonkey" "$img" ;;
  whatsapp-bridge)
    img=ghcr.io/hongkongkiwi-selfhosted/opnsense-os-whatsapp-bridge:latest
    pull "$img"; run whatsapp-bridge -p 9510:9510 \
      -e WHATSAPP_LISTEN=0.0.0.0:9510 -e WHATSAPP_DATA_DIR=/var/lib/whatsapp-bridge \
      -e WHATSAPP_DEVICE_NAME="${WHATSAPP_DEVICE_NAME:-Apple Container}" \
      -v "$data:/var/lib/whatsapp-bridge" "$img" ;;
  wechat-bridge)
    img=ghcr.io/hongkongkiwi-selfhosted/opnsense-os-wechat-bridge:latest
    pull "$img"; run wechat-bridge -p 9511:9511 \
      -e WECHAT_LISTEN=0.0.0.0:9511 -e WECHAT_DATA_DIR=/var/lib/wechat-bridge \
      -v "$data:/var/lib/wechat-bridge" "$img" ;;
  cliproxyapi)
    img=eceasy/cli-proxy-api:v8.1.31
    [ -f "$data/config.yaml" ] || { echo "create $data/config.yaml from the CLIProxyAPI docs first" >&2; exit 1; }
    pull "$img"; run cliproxyapi -p 8317:8317 -p 8085:8085 \
      -v "$data/config.yaml:/CLIProxyAPI/config.yaml:ro" \
      -v "$data/auths:/root/.cli-proxy-api" \
      -v "$data/logs:/CLIProxyAPI/logs" \
      -v "$data/plugins:/CLIProxyAPI/plugins" "$img" ;;
  rustdesk-server)
    img=rustdesk/rustdesk-server:1.1.16
    relay="${RUSTDESK_RELAY_HOST:-$(hostname)}"
    pull "$img"
    run rustdesk-hbbs -p 21115:21115 -p 21116:21116 -p 21116:21116/udp -p 21118:21118 \
      -v "$data:/root" "$img" hbbs -r "$relay:21117"
    run rustdesk-hbbr -p 21117:21117 -p 21119:21119 -v "$data:/root" "$img" hbbr ;;
  rustpbx)
    img=ghcr.io/restsend/rustpbx:latest
    [ -f "$data/config.toml" ] || { echo "create $data/config.toml from apps/rustpbx/config.toml.example first" >&2; exit 1; }
    pull "$img"; run rustpbx -p 8080:8080 -p 5060:5060 -p 5060:5060/udp \
      -v "$data/config.toml:/app/config.toml:ro" -v "$data/data:/app/data" "$img" --conf /app/config.toml ;;
  turn)
    img=coturn/coturn:latest
    [ -f "$data/turnserver.conf" ] || { echo "create $data/turnserver.conf from apps/turn/turnserver.conf.example first" >&2; exit 1; }
    pull "$img"; run turn -p 3478:3478 -p 3478:3478/udp -p 5349:5349 -p 5349:5349/udp \
      -p 49160-49200:49160-49200/udp \
      -v "$data/turnserver.conf:/etc/turnserver.conf:ro" "$img" -c /etc/turnserver.conf ;;
  anisette-v3-server)
    img=dadoum/anisette-v3-server:latest
    pull "$img"; run anisette-v3-server -p 6969:6969 \
      -v "$data:/home/Alcoholic/.config/anisette-v3/lib" "$img" ;;
  codex-as-api)
    img=ghcr.io/hongkongkiwi-ai-lab/codex-as-api:latest
    pull "$img"; run codex-as-api -p 18080:18080 \
      -e CODEX_AS_API_HOST=0.0.0.0 -e CODEX_AS_API_PORT=18080 -e CODEX_AS_API_HOME=/data \
      -e CODEX_AS_API_ADMIN_KEY="${CODEX_AS_API_ADMIN_KEY:-}" \
      -e CODEX_AS_API_MODEL="${CODEX_AS_API_MODEL:-}" -v "$data:/data" "$img" ;;
  gemini-web2api)
    img=ghcr.io/hongkongkiwi-ai-lab/gemini-web2api-go:latest
    pull "$img"; run gemini-web2api -p 8083:8083 \
      -e ADMIN_TOKEN="${ADMIN_TOKEN:-change-me-in-production}" -e TZ="${TZ:-UTC}" \
      -v "$data:/data" "$img" ;;
  cf-openwarp)
    img=ghcr.io/hongkongkiwi-cloudflare/cf-openwarp:latest
    [ -n "${OPENWARP_MASTER_KEY:-}" ] || { echo "set OPENWARP_MASTER_KEY to a base64 32-byte key" >&2; exit 1; }
    pull "$img"; run cf-openwarp -p 8080:8080 \
      -e ADDR=0.0.0.0:8080 -e DATABASE_URL=sqlite:///data/openwarp.db \
      -e OPENWARP_ENV=production -e OPENWARP_MASTER_KEY="$OPENWARP_MASTER_KEY" \
      -e OPENWARP_PUBLIC_URL="${OPENWARP_PUBLIC_URL:-http://localhost:8080}" \
      -v "$data:/data" "$img" ;;
  cf-rustrak)
    img=rustrak/rustrak-server:latest
    [ -n "${SESSION_SECRET_KEY:-}" ] || { echo "set SESSION_SECRET_KEY (openssl rand -hex 32)" >&2; exit 1; }
    pull "$img"; run cf-rustrak -p 8080:8080 \
      -e SESSION_SECRET_KEY="$SESSION_SECRET_KEY" -e PUBLIC_URL="${PUBLIC_URL:-http://localhost:8080}" \
      -e CREATE_SUPERUSER="${CREATE_SUPERUSER:-}" -e RUSTRAK_TELEMETRY=off -e RUSTRAK_METRICS=off \
      -v "$data:/data" "$img" ;;
  smartone-aon-bridge)
    img=ghcr.io/hongkongkiwi-selfhosted/opnsense-os-smartone-aon-bridge:latest
    [ -f "$data/config.xml" ] || { echo "copy config.example.xml to $data/config.xml and edit it first" >&2; exit 1; }
    mkdir -p "$data/state"
    pull "$img"; run smartone-aon-bridge -p 8765:8765 \
      -v "$data/config.xml:/conf/config.xml:ro" \
      -v "$data/state:/var/db/smartone-aon" "$img" serve --config /conf/config.xml ;;
  mcpmux)
    img=ghcr.io/hongkongkiwi-ai-lab/mcpmux:latest
    pull "$img"; run mcpmux -p 45818:45818 -p 45820:45820 \
      -e MCPMUX_DATA_DIR=/data -e MCPMUX_HOST=0.0.0.0 -e MCPMUX_PORT=45818 \
      -e MCPMUX_KEY_PROVIDER=file \
      -e MCPMUX_PUBLIC_BASE_URL="${MCPMUX_PUBLIC_BASE_URL:-}" \
      -e MCPMUX_ADMIN_HOST=0.0.0.0 -e MCPMUX_ADMIN_PORT=45820 \
      -e MCPMUX_ADMIN_TOKEN="${MCPMUX_ADMIN_TOKEN:-}" \
      -e MCPMUX_ADMIN_ORIGIN="${MCPMUX_ADMIN_ORIGIN:-http://localhost:45820}" \
      -e MCPMUX_WEB_CALLBACK="${MCPMUX_WEB_CALLBACK:-0}" \
      -v "$data:/data" "$img" ;;
esac
echo "started $app (data: $data). Logs: container logs -f ${app}"
