# RustPBX

SIP PBX and WebRTC gateway from
[`opnsense-os-rustpbx`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-rustpbx)
(upstream `restsend/rustpbx`).

- **Image:** `ghcr.io/restsend/rustpbx:latest` (multi-arch)
- **Networking:** host network (upstream recommends it for SIP/RTP)
- **Data:** `${APPDATA:-/mnt/tank/apps/rustpbx}` with `config.toml` and `data/`

Copy the example config and edit it before starting:

```sh
mkdir -p /mnt/tank/apps/rustpbx/data
cp apps/rustpbx/config.toml.example /mnt/tank/apps/rustpbx/config.toml
```

Then adjust `database_url`, extensions/passwords, listening addresses and RTP
settings. Use `network_mode: host` (or publish the SIP/RTP ports explicitly if
you switch to bridge networking), and open the SIP UDP/TCP port (5060), the
HTTP console port (8080) and the RTP UDP range on your firewall/VLAN. The
built-in console is at `http://<truenas>:8080/console`. See the upstream
[configuration guide](https://github.com/restsend/rustpbx/blob/main/docs/configuration.md)
for all options.
