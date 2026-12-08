#!/bin/bash
# Step 1 of the newsroom domain change. Run as root on the Rangeway VPS any time
# after the DNS record for newsroom.currentmile.com points at this server:
#   curl -fsSL https://raw.githubusercontent.com/Rangeway/rangeway-newsroom/current-mile-rebrand/ops/newsroom-domain-step1-add-currentmile.sh | sudo bash
# Serves the newsroom on newsroom.currentmile.com as well as newsroom.rangeway.co,
# with one certificate covering both. Nothing redirects yet. Safe to re-run.
set -euo pipefail

OLD=newsroom.rangeway.co
NEW=newsroom.currentmile.com

CONF=$(grep -lE "server_name[^;]*\b${OLD//./\\.}\b" /etc/nginx/sites-enabled/* 2>/dev/null | head -1 || true)
[ -n "$CONF" ] || { echo "No enabled Nginx site names $OLD. Stopping."; exit 1; }
CONF=$(readlink -f "$CONF")
echo "Newsroom site file: $CONF"

if ! getent hosts "$NEW" >/dev/null; then
  echo "$NEW does not resolve yet. Add the DNS record first, then re-run."; exit 1
fi

cp -n "$CONF" "$CONF.pre-currentmile" || true
if ! grep -qE "server_name[^;]*\b${NEW//./\\.}\b" "$CONF"; then
  sed -i -E "s/(server_name[^;]*\b${OLD//./\\.}\b)/\1 ${NEW}/" "$CONF"
fi
nginx -t
systemctl reload nginx

certbot --nginx -d "$OLD" -d "$NEW" --expand --non-interactive --keep-until-expiring
nginx -t
systemctl reload nginx

echo "Done. Both https://$OLD and https://$NEW serve the newsroom."
