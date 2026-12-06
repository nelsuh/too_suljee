#!/bin/sh
# Run ON the game server (g2 or g3) from a folder holding the three deploy files.
# First deploy only. Usage: sh setup.sh g2   (or g3)
set -e
SRV=${1:-g2}; SLUG=too-suljee; B=/opt/usion-games
sed "s/\.g2\.usions\.com/.$SRV.usions.com/" $SLUG.caddy | sudo tee $B/sites/$SLUG.caddy >/dev/null
sudo cp $SLUG.yml  $B/games/$SLUG.yml
sudo cp $SLUG.conf $B/autodeploy/$SLUG.conf
sudo touch $B/env/$SLUG.env && sudo chmod 600 $B/env/$SLUG.env
sudo docker compose -f $B/games/$SLUG.yml up -d
sudo docker exec edge-caddy caddy validate --config /etc/caddy/Caddyfile
sudo docker exec edge-caddy caddy reload   --config /etc/caddy/Caddyfile   # reload only, never restart
sudo systemctl enable --now usion-autodeploy@$SLUG.timer
echo "$(date -u +%FT%TZ) $SLUG image first-deploy manual" | sudo tee -a $B/releases.log
sleep 5; wget -qO- http://127.0.0.1/health -S --header "Host: $SLUG.$SRV.usions.com" 2>&1 | tail -3 || true
echo "Open https://$SLUG.$SRV.usions.com"
