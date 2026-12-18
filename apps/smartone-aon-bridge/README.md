# SmarTone AON Bridge

Standalone SmarTone Add-on Numbers SMS bridge from
[`opnsense-os-smartone-aon-bridge`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-smartone-aon-bridge):
polls add-on numbers, fans SMS to chat channels, supports cost-gated replies,
and can expose an optional MCP endpoint. This app is for running the daemon
outside OPNsense; the OPNsense plugin remains available separately.

- **Image:** `ghcr.io/hongkongkiwi-selfhosted/opnsense-os-smartone-aon-bridge:latest`
- **Port:** `8765/tcp` only when `mcp_enabled=1`
- **Config:** `${APPDATA:-/mnt/tank/apps/smartone-aon-bridge}/config.xml` → `/conf/config.xml` (read-only)
- **State:** `${APPDATA:-/mnt/tank/apps/smartone-aon-bridge}/state` → `/var/db/smartone-aon`

Create the config before starting. Use the repository's
[`config.example.xml`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-smartone-aon-bridge/blob/main/config.example.xml)
as a template and replace the placeholder number, WAHA/Telegram/channel
settings and, if you enable MCP, the bearer token:

```sh
mkdir -p /mnt/tank/apps/smartone-aon-bridge/state
chown -R 10001:10001 /mnt/tank/apps/smartone-aon-bridge/state
# create /mnt/tank/apps/smartone-aon-bridge/config.xml
```

The daemon needs one OTP login per SmarTone account before serving. Run the
CLI inside the container and verify the code from your phone:

```sh
docker exec smartone-aon-bridge \
  smartone-aon-daemon send-otp --config /conf/config.xml
docker exec smartone-aon-bridge \
  smartone-aon-daemon verify-otp --config /conf/config.xml --code 123456
```

Sessions persist under `/var/db/smartone-aon`; mount `state` as shown in the
compose file. `bridge_mode=manual` is recommended when running outside OPNsense
so channel configuration is explicit. Leave `mcp_enabled=0` unless you need the
optional MCP listener; if enabled, keep the token private and firewall port 8765.
The image publishes `linux/amd64` and `linux/arm64`; set build arg
`BUILD_FEATURES=safe` for a receive-only build (default is full).
