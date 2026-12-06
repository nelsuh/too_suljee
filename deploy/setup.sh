#!/bin/sh
# Run ON the game server (g2 or g3) from a folder holding the three deploy files.
# First deploy only. Usage: sh setup.sh g2   (or g3)
set -e
SRV=${1:-g2}; SLUG=too-suljee; B=/opt/usion-games
sed "s/\.g2\.usions\.com/.$SRV.usions.com/" $SLUG.caddy | sudo tee $B/sites/$SLUG.caddy >/dev/null
sudo cp $SLUG.yml  $B/games/$SLUG.yml
sudo cp $SLUG.conf $B/autodeploy/$SLUG.conf
sudo touch $B/env/$SLUG.env && sudo chmod 600 $B/env/$SLUG.env
# own compose project name, like bin/autodeploy.sh (every game's service is called "app")
sudo docker compose -p game-$SLUG -f $B/games/$SLUG.yml up -d
sudo docker exec edge-caddy caddy validate --config /etc/caddy/Caddyfile
sudo docker exec edge-caddy caddy reload   --config /etc/caddy/Caddyfile   # reload only, never restart
sudo systemctl enable --now usion-autodeploy@$SLUG.timer
REV=$(sudo docker inspect -f '{{index .Config.Labels "org.opencontainers.image.revision"}}' game-$SLUG)
echo "$(date -u +%FT%TZ) $SLUG image $REV manual-first-deploy" | sudo tee -a $B/releases.log
sleep 5; sudo docker exec game-$SLUG wget -qO- http://127.0.0.1:8080/health; echo
echo "Open https://$SLUG.$SRV.usions.com"
