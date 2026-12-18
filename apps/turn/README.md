# STUN/TURN (coturn)

Authenticated STUN/TURN relay for WebRTC from
[`opnsense-os-turn`](https://github.com/hongkongkiwi-selfhosted/opnsense-os-turn),
using the upstream `coturn/coturn` image.

- **Image:** `coturn/coturn:latest` (multi-arch)
- **Ports:** `3478/tcp+udp`, `5349/tcp+udp`, relay UDP `49160-49200`
- **Data:** `${APPDATA:-/mnt/tank/apps/turn}`

Copy the example config and set a real password before starting:

```sh
mkdir -p /mnt/tank/apps/turn
cp apps/turn/turnserver.conf.example /mnt/tank/apps/turn/turnserver.conf
```

Set `external-ip` when clients connect from outside the LAN and forward the
ports above. Use `user=name:password` entries (or a time-limited credential
secret if you match your signalling service). For TLS/DTLS, mount the
certificate/key into the container and add the `tls-listening-port`/`cert`/
`pkey` lines in `turnserver.conf`.
