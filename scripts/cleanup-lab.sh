#!/usr/bin/env bash
set -euo pipefail
docker compose down 2>/dev/null || true
sudo rm -f /etc/ssh/sshd_config.d/99-uas.conf
sudo systemctl reload ssh
sudo ufw --force reset
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 192.168.0.0/16 to any port 22 proto tcp
sudo ufw --force enable
sudo tailscale logout || true