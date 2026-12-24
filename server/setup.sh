#!/bin/bash
# Sets up a fresh Ubuntu 24.04 server to run the Redwood website Slack bot and the monthly paper update (README.md).
# Run it as root:
#   scp server/* root@<ip>: && ssh root@<ip> bash setup.sh
# Safe to re-run. Afterwards put the secrets in ~redwood/redwood-website/bot/.env and start the bot (README.md).
set -euo pipefail
NODE_VERSION=25.8.0
REPO=https://github.com/redwood-center/redwood-website.git
HOME_DIR=/home/redwood

# Everyone logs in as `redwood`, each with their own SSH key (one line each in ~redwood/.ssh/authorized_keys).
# The keys root was created with are copied over.
id redwood &>/dev/null || adduser --disabled-password --gecos "" redwood
echo "redwood ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/redwood
chmod 440 /etc/sudoers.d/redwood
install -d -m 700 -o redwood -g redwood "$HOME_DIR/.ssh"
touch "$HOME_DIR/.ssh/authorized_keys"
sort -u /root/.ssh/authorized_keys "$HOME_DIR/.ssh/authorized_keys" -o "$HOME_DIR/.ssh/authorized_keys"
chown redwood:redwood "$HOME_DIR/.ssh/authorized_keys"
chmod 600 "$HOME_DIR/.ssh/authorized_keys"

# Firewall: SSH only (the bot connects out to Slack, so it needs no open port).
ufw allow OpenSSH
ufw --force enable

# 2 GB of swap, so a big build can't run the 2 GB server out of memory.
if [ ! -f /swapfile ]; then
  fallocate -l 2G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi

# Packages (Ubuntu installs security updates by itself, with unattended-upgrades) and Node in /usr/local.
apt-get update -q
apt-get install -y -q git curl xz-utils libatomic1 python3-venv unattended-upgrades
if [ "$(node -v 2>/dev/null)" != "v$NODE_VERSION" ]; then
  curl -fsSL "https://nodejs.org/dist/v$NODE_VERSION/node-v$NODE_VERSION-linux-x64.tar.xz" |
    tar -xJ -C /usr/local --strip-components=1 --wildcards '*/bin' '*/include' '*/lib' '*/share'
fi

# The code: a clone of the website repo, with the bot's dependencies.
[ -d "$HOME_DIR/redwood-website" ] || sudo -u redwood git clone -q "$REPO" "$HOME_DIR/redwood-website"
(cd "$HOME_DIR/redwood-website/bot" && sudo -u redwood npm ci --no-fund --no-audit)
sudo -u redwood mkdir -p "$HOME_DIR/redwood-website/bot/state"

# Python for the paper update (scripts/papers/), in ~redwood/papers-venv. Versions match the ones that made the
# existing SPECTER2 embeddings.
if ! "$HOME_DIR/papers-venv/bin/python" -c "import torch, adapters, bs4" 2>/dev/null; then
  sudo -u redwood python3 -m venv "$HOME_DIR/papers-venv"
  sudo -u redwood "$HOME_DIR/papers-venv/bin/pip" install -q --index-url https://download.pytorch.org/whl/cpu torch==2.14.1
  sudo -u redwood "$HOME_DIR/papers-venv/bin/pip" install -q transformers==4.57.6 adapters==1.3.0 numpy requests beautifulsoup4
fi

# The bot as a service (starts at boot, restarts if it exits; started once bot/.env exists), and the monthly paper
# update as a timer.
cp "$(dirname "$0")"/redwood-bot.service "$(dirname "$0")"/redwood-papers.{service,timer} /etc/systemd/system/
systemctl daemon-reload
systemctl enable redwood-bot
systemctl enable --now redwood-papers.timer
echo "Done. Next: put the secrets in $HOME_DIR/redwood-website/bot/.env, then: sudo systemctl start redwood-bot"
