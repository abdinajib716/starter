#!/usr/bin/env bash
# Run with: sudo bash /home/karshe/startup-prod/nginx/install.sh
# Requires DNS: startup.mrk.so -> this server (141.136.42.174 / 2a02:4780:f:39f3::1)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SITE=/etc/nginx/sites-available/startup.mrk.so

ip=$(getent ahostsv4 startup.mrk.so | awk 'NR==1{print $1}')
if [ "$ip" != "141.136.42.174" ]; then
  echo "startup.mrk.so resolves to '$ip', not 141.136.42.174: fix the A record first." >&2
  exit 1
fi

if [ ! -f /etc/letsencrypt/live/startup.mrk.so/fullchain.pem ]; then
  echo "== Step 1: HTTP-only site for the ACME challenge"
  install -m 644 "$HERE/startup-http-only.conf" "$SITE"
  ln -sf "$SITE" /etc/nginx/sites-enabled/startup.mrk.so
  nginx -t && systemctl reload nginx
  echo "== Step 2: Let's Encrypt certificate"
  certbot certonly --webroot -w /var/www/html -d startup.mrk.so \
    --non-interactive --agree-tos --register-unsafely-without-email --keep-until-expiring
fi

echo "== Step 3: full HTTPS site"
install -m 644 "$HERE/startup.mrk.so.conf" "$SITE"
ln -sf "$SITE" /etc/nginx/sites-enabled/startup.mrk.so
nginx -t && systemctl reload nginx
echo "Done: https://startup.mrk.so"
