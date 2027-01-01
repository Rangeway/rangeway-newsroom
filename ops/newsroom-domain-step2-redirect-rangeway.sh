#!/bin/bash
# Step 2 of the newsroom domain change. Run as root on January 1, after the
# Current Mile rebrand is merged and step 1 has run:
#   curl -fsSL https://raw.githubusercontent.com/Rangeway/rangeway-newsroom/main/ops/newsroom-domain-step2-redirect-rangeway.sh | sudo bash
# Sends every newsroom.rangeway.co address to the same path on
# newsroom.currentmile.com with a permanent redirect, so old article links keep
# working. Safe to re-run. To undo, restore the .pre-redirect copy and reload.
set -euo pipefail

OLD=newsroom.rangeway.co
NEW=newsroom.currentmile.com

CONF=$(grep -lE "server_name[^;]*\b${NEW//./\\.}\b" /etc/nginx/sites-enabled/* 2>/dev/null | head -1 || true)
[ -n "$CONF" ] || { echo "Step 1 has not run: no Nginx site names $NEW. Stopping."; exit 1; }
CONF=$(readlink -f "$CONF")
echo "Newsroom site file: $CONF"

if ! grep -q "return 301 https://${NEW}\$request_uri" "$CONF"; then
  cp "$CONF" "$CONF.pre-redirect"
  # After every server_name line that lists the old host, send that host to the new one.
  sed -i -E "/server_name[^;]*\b${OLD//./\\.}\b/a\\    if (\$host = ${OLD}) { return 301 https://${NEW}\$request_uri; }" "$CONF"
fi
nginx -t
systemctl reload nginx

echo "Checking:"
curl -sI "https://${OLD}/press.html" | grep -iE "^HTTP|^location" || true
echo "Done. https://$OLD now redirects to https://$NEW."
