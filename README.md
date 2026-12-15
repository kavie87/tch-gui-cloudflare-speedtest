# tch-gui-cloudflare-speedtest

Unofficial Cloudflare speed test replacement for Technicolor gateways running [tch-gui-unhide](https://github.com/seud0nym/tch-gui-unhide).

## Status

Initial development snapshot. The modem implementation was tested on a rooted Telstra DJA0231 running firmware 20.3.c.0501. A standalone clean installation has not yet been validated.

Features: Cloudflare download/upload measurements, average ICMP ping, local JSON history, orange GO button, simplified history table, and local recovery after compatible GUI updates.

The engine uses wwan0, IPv4, curl with certificate validation, and approximately 46 MB of payload per test. Loaded latency and packet loss are not measured. This is not the official Cloudflare browser speed test.

No firmware backups, credentials or personal results are included. Do not install on an unsupported gateway.
