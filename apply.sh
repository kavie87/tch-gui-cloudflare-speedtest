#!/bin/sh
set -eu
D=/root/cloudflare-speedtest
G=/www/docroot/modals/diagnostics-speedtest-modal.lp
M=/usr/share/transformer/mappings/rpc/gui.speedtest.map
C=/www/docroot/css/common-override.css
mkdir /tmp/cloudflare-recovery.lock 2>/dev/null || exit 0
trap 'rmdir /tmp/cloudflare-recovery.lock' EXIT
trap 'exit 1' INT TERM
[ -s "$G" ] && [ -s "$M" ] && [ -f "$C" ]
changed=0
mapchanged=0
if ! grep -qF CLOUDFLARE_BACKEND "$M"; then
 cp -p "$M" "$D/original.map"
 lua "$D/patch-mapping.lua" "$M"
 mapchanged=1
fi
if ! grep -qF cloudflare-speedtest-logo "$G"; then
 cp -p "$G" "$D/original.lp"
 lua "$D/patch-gui.lua" "$G"
 changed=1
fi
if ! grep -qF 'cloudflare-speedtest END' "$C"; then
 ! grep -qF 'cloudflare-speedtest BEGIN' "$C" || exit 1
 printf '\n' >> "$C"
 cat "$D/cloudflare.css" >> "$C"
 changed=1
fi
if [ "$mapchanged" = 1 ]; then /etc/init.d/transformer restart; fi
if [ "$changed" = 1 ] || [ "$mapchanged" = 1 ]; then /etc/init.d/nginx restart; fi
