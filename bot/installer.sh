#!/bin/sh
# Installe le bot Meep sur un VPS Linux (ADR-046). À lancer en root :
#   curl -fsSL https://raw.githubusercontent.com/Kuamyu/meep-releases/main/bot/installer.sh | sh
# Relancer le script ne casse rien : il garde le jeton déjà posé et remet le bot à jour.
set -eu
DOSSIER=/opt/meep-bot

if ! command -v docker >/dev/null 2>&1; then
  echo "Installation de Docker…"
  curl -fsSL https://get.docker.com | sh
fi

mkdir -p "$DOSSIER"
cd "$DOSSIER"
curl -fsSL -o docker-compose.yml https://raw.githubusercontent.com/Kuamyu/meep-releases/main/bot/docker-compose.yml

if [ ! -s .env ]; then
  printf "Colle le jeton du bot Meep (il ne s'affiche pas), puis Entrée : "
  stty -echo < /dev/tty
  read -r JETON < /dev/tty
  stty echo < /dev/tty
  echo
  [ -n "$JETON" ] || { echo "Aucun jeton : rien n'est lancé."; exit 1; }
  umask 077
  printf 'DISCORD_BOT_TOKEN=%s\n' "$JETON" > .env
fi
chmod 600 .env

docker compose pull
docker compose up -d

LIGNE="*/15 * * * * cd $DOSSIER && docker compose pull -q && docker compose up -d >/dev/null 2>&1"
( crontab -l 2>/dev/null | grep -v meep-bot ; echo "$LIGNE # meep-bot" ) | crontab -

sleep 5
docker logs --tail 5 meep-bot
echo
echo "C'est fait. Meep doit apparaître « en ligne » sur le Discord de la Beta d'ici une minute."
