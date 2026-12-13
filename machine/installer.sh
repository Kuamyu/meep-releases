#!/bin/bash
# Prépare la machine Linux de Meep sur l'Umbrel (Machines, Ubuntu 26.04) : Docker, Wine par image Docker,
# écran virtuel pour l'app, et un runner GitHub en service qui redémarre seul. À lancer depuis le terminal de la machine :
#   curl -fsSL https://raw.githubusercontent.com/Kuamyu/meep-releases/main/machine/installer.sh | sudo bash
# Relancer le script ne casse rien : un runner déjà posé est gardé.
set -euo pipefail
DEPOT=https://github.com/Kuamyu/Meep.GG
DOSSIER=/opt/actions-runner
COMPTE=meep
NOM=machine-linux

[ "$(id -u)" -eq 0 ] || { echo "Lance-le avec sudo."; exit 1; }

echo "1/4 Outils de base…"
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq curl git gh jq tar xvfb xauth libgtk-3-0t64 libnss3 libxss1 libasound2t64 libgbm1 >/dev/null || \
  apt-get install -y -qq curl git gh jq tar xvfb xauth libgtk-3-0 libnss3 libxss1 libasound2 libgbm1 >/dev/null

echo "2/4 Docker…"
command -v docker >/dev/null 2>&1 || curl -fsSL https://get.docker.com | sh
id "$COMPTE" >/dev/null 2>&1 || useradd -m -s /bin/bash "$COMPTE"
usermod -aG docker "$COMPTE"
# Comme sur les machines de GitHub, les étapes qui installent un outil (sudo apt) passent sans mot de passe.
echo "$COMPTE ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/meep-runner
chmod 440 /etc/sudoers.d/meep-runner

echo "3/4 Image Wine d'electron-builder (environ 2 Go, une seule fois)…"
docker pull -q electronuserland/builder:wine

echo "4/4 Runner GitHub…"
mkdir -p "$DOSSIER"
chown "$COMPTE:$COMPTE" "$DOSSIER"
cd "$DOSSIER"
if [ ! -f .runner ]; then
  VERSION=$(curl -fsSL https://api.github.com/repos/actions/runner/releases/latest | jq -r .tag_name | sed 's/^v//')
  sudo -u "$COMPTE" curl -fsSL -o runner.tar.gz "https://github.com/actions/runner/releases/download/v$VERSION/actions-runner-linux-x64-$VERSION.tar.gz"
  sudo -u "$COMPTE" tar xzf runner.tar.gz
  rm runner.tar.gz
  ./bin/installdependencies.sh >/dev/null
  printf "Colle le jeton de la page GitHub « New self-hosted runner » (il ne s'affiche pas), puis Entrée : "
  read -rs JETON < /dev/tty
  echo
  [ -n "$JETON" ] || { echo "Aucun jeton : runner non posé. Relance le script."; exit 1; }
  sudo -u "$COMPTE" ./config.sh --unattended --url "$DEPOT" --token "$JETON" --name "$NOM" \
    --labels self-hosted,Linux,X64,machine --work _work --replace
  unset JETON
fi
./svc.sh install "$COMPTE" >/dev/null 2>&1 || true
./svc.sh start >/dev/null 2>&1 || true
./svc.sh status | grep -E "active|inactive|failed" | head -1

echo
echo "C'est fait. Le runner « $NOM » doit apparaître « Idle » sur GitHub d'ici une minute."
