# Cloudflare Speed Test for tch-gui-unhide

Unofficial replacement for the Ookla diagnostics speed test on rooted Technicolor gateways running [tch-gui-unhide](https://github.com/seud0nym/tch-gui-unhide). Not affiliated with Cloudflare.

## Development status

The original local implementation works on a Telstra DJA0231, firmware 20.3.c.0501, using Vodafone LTE. This standalone package is adapted from that implementation but has not been tested as a fresh installation. Fixed-line and failover support are intended, not verified.

## Features

- Cloudflare download and upload tests, average ICMP ping to 1.1.1.1.
- IPv4 route-based interface selection and ISP lookup through ipinfo.io.
- TLS certificate verification, local JSON history and simplified GUI.
- Minute-based recovery of missing customisations after compatible GUI updates.

## Installation (development/testing only)

Back up your gateway first and ensure local recovery access. Download or clone this repository, extract all files together on the gateway, and from that directory run as root:

```sh
sh install.sh
```

Requires an existing compatible tch-gui-unhide Speed Test page, curl, Lua 5.1 with dkjson and lfs, BusyBox utilities and a valid CA bundle. The installer checks patch compatibility on temporary copies before applying changes. Existing development installations are deliberately refused; do not delete their directories to bypass this check.

Refresh the browser and open Diagnostics > Speed Test.

## Removal

```sh
sh /root/cloudflare-speedtest/uninstall.sh
```

Restores saved GUI and mapping files, removes the CSS block and scheduled recovery. Local history and package files are retained. Back up newer GUI changes before removal; restoring saved files can overwrite later modifications.

## Limitations

Approximately 46 MB of payload per test. Single-transfer measurements are not equivalent to the official Cloudflare browser test and may underestimate fast connections. Loaded latency and packet loss are not measured. ISP lookup sends your public IP to ipinfo.io and may identify the wholesale carrier; failure falls back to Unknown ISP. VPN routes can influence interface selection. Recovery depends on compatible upstream templates and is not guaranteed for future releases. No firmware backups or personal results are distributed.

## Files

- speedtest: test engine
- patch-mapping.lua: Transformer integration
- patch-gui.lua: GUI patch
- cloudflare.css: styling
- apply.sh: recovery
- install.sh / uninstall.sh: development installation and removal
