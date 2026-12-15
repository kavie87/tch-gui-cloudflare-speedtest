#!/bin/sh
set -eu
# Run from an extracted repository checkout on the gateway.
SRC="$(cd "$(dirname "$0")" && pwd)"
D=/root/cloudflare-speedtest
[ "$(id -u)" = 0 ]
for cmd in lua curl ip awk pgrep sed tr; do command -v "$cmd" >/dev/null; done
lua -e 'require("dkjson");require("lfs")'
[ -s /etc/ssl/certs/ca-certificates.crt ]
G=/www/docroot/modals/diagnostics-speedtest-modal.lp
M=/usr/share/transformer/mappings/rpc/gui.speedtest.map
C=/www/docroot/css/common-override.css
# Existing development installations require manual migration.
[ ! -e "$D" ] || { echo "Existing installation: manual migration required"; exit 1; }
! grep -qF CLOUDFLARE_BACKEND "$M"
! grep -qF cloudflare-speedtest-logo "$G"
! grep -qF cloudflare-speedtest "$C"
T="$(mktemp -d /tmp/cf-install.XXXXXX)"
trap 'rm -rf "$T"' EXIT
cp "$G" "$T/gui"
cp "$M" "$T/map"
lua "$SRC/patch-gui.lua" "$T/gui"
lua "$SRC/patch-mapping.lua" "$T/map"
sh -n "$SRC/speedtest"
sh -n "$SRC/apply.sh"
mkdir -p "$D"
for f in speedtest patch-gui.lua patch-mapping.lua cloudflare.css apply.sh uninstall.sh; do cp "$SRC/$f" "$D/$f"; done
chmod 755 "$D/speedtest" "$D/apply.sh" "$D/uninstall.sh"
"$D/apply.sh"
CRON=/etc/crontabs/root
grep -qF '/root/cloudflare-speedtest/apply.sh' "$CRON" || printf '\n* * * * * /root/cloudflare-speedtest/apply.sh\n' >> "$CRON"
/etc/init.d/cron restart
echo "Installed. Refresh the browser."
