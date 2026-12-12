#!/bin/bash
# Retires fieldnotes.rangeway.co (Buttondown) by redirecting it to the Field Notes
# archive on the Newsroom. Run as root on the VPS after Buttondown is cancelled
# and the DNS record for fieldnotes.rangeway.co points at this server:
#   curl -fsSL https://raw.githubusercontent.com/Rangeway/rangeway-newsroom/main/ops/fieldnotes-redirect-rangeway.sh | sudo bash
# Each old issue address goes to its new page; everything else goes to the archive.
# Safe to re-run. To undo, remove the site file and reload Nginx.
set -euo pipefail

OLD=fieldnotes.rangeway.co
NEW=https://newsroom.currentmile.com/fieldnotes
CONF=/etc/nginx/sites-available/fieldnotes-redirect

if ! getent hosts "$OLD" | grep -q "72.60.71.39"; then
  echo "$OLD does not point at this server yet. Change the DNS record first, then re-run."; exit 1
fi

cat > "$CONF" <<NGINX
map \$request_uri \$fieldnotes_target {
    default                                          $NEW/;
    ~^/archive/rangeway-energy-field-notes-1/?       $NEW/field-notes-1/;
    ~^/archive/rangeway-energy-field-notes-2/?       $NEW/field-notes-2/;
    ~^/archive/rangeway-energy-field-notes-3/?       $NEW/field-notes-3/;
    ~^/archive/rangeway-energy-field-notes-4/?       $NEW/field-notes-4/;
    ~^/archive/rangeway-energy-field-notes-5/?       $NEW/field-notes-5/;
    ~^/archive/rangeway-field-notes-6/?              $NEW/field-notes-6/;
    ~^/archive/rangeway-field-notes-7/?              $NEW/field-notes-7/;
}
server {
    listen 80;
    listen [::]:80;
    server_name $OLD;
    location /.well-known/acme-challenge/ { root /var/www/html; }
    location / { return 301 \$fieldnotes_target; }
}
NGINX
ln -sf "$CONF" /etc/nginx/sites-enabled/fieldnotes-redirect
nginx -t
systemctl reload nginx
certbot --nginx -d "$OLD" --non-interactive --keep-until-expiring --redirect
nginx -t
systemctl reload nginx

echo "Checking:"
curl -sI "https://$OLD/archive/rangeway-field-notes-7/" | grep -iE "^HTTP|^location" || true
echo "Done. https://$OLD now redirects to $NEW/."
