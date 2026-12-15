#!/bin/sh
set -eu
D=/root/cloudflare-speedtest
G=/www/docroot/modals/diagnostics-speedtest-modal.lp
M=/usr/share/transformer/mappings/rpc/gui.speedtest.map
C=/www/docroot/css/common-override.css
[ -s "$D/original.lp" ] && [ -s "$D/original.map" ]
sed -i '\|/root/cloudflare-speedtest/apply.sh|d' /etc/crontabs/root
/etc/init.d/cron restart
cp -p "$D/original.lp" "$G"
cp -p "$D/original.map" "$M"
sed -i '/cloudflare-speedtest BEGIN/,/cloudflare-speedtest END/d' "$C"
/etc/init.d/transformer restart
/etc/init.d/nginx restart
echo "Original GUI restored. Local history and package retained at $D."
