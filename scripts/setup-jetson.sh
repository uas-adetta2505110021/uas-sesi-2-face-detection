#!/usr/bin/env bash
set -euo pipefail
NIM_LIST=("NIM1" "NIM2" "NIM3")
PUBKEY_FILE="${PUBKEY_FILE:-$HOME/.ssh/authorized_keys}"

docker ps -aq | xargs -r docker rm -f || true
docker volume ls -q | xargs -r docker volume rm || true
sudo ufw --force reset
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo tailscale logout 2>/dev/null || true

for n in "${NIM_LIST[@]}"; do
  id "uas-$n" &>/dev/null || sudo useradd -m -s /bin/bash "uas-$n"
  sudo usermod -aG sudo,docker "uas-$n"
  sudo mkdir -p "/home/uas-$n/.ssh"
  [ -f "$PUBKEY_FILE" ] && sudo cp "$PUBKEY_FILE" "/home/uas-$n/.ssh/authorized_keys"
  sudo chown -R "uas-$n:uas-$n" "/home/uas-$n/.ssh"
  sudo chmod 700 "/home/uas-$n/.ssh"
  sudo chmod 600 "/home/uas-$n/.ssh/authorized_keys" 2>/dev/null || true
done

sudo tee /etc/ssh/sshd_config.d/99-uas.conf >/dev/null <<'EOF'
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
PubkeyAuthentication yes
EOF
sudo systemctl reload ssh

sudo mkdir -p /srv/uas/data
sudo chown 1000:1000 /srv/uas/data
sudo chmod 0770 /srv/uas/data