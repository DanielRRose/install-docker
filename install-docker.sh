#!/usr/bin/env bash
set -euo pipefail

# install-docker.sh
# Usage: curl -fsSL https://raw.githubusercontent.com/DanielRRose/install-docker/main/install-docker.sh | sudo bash

# --- Preflight ---
if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo." >&2
  exit 1
fi

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "Linux only." >&2
  exit 1
fi

# --- Remove conflicting packages (fresh installs skip this silently) ---
if dpkg -l 2>/dev/null | grep -qE '^ii\s+(docker\.io|docker-compose|docker-compose-v2|podman-docker|containerd|runc)\s'; then
  echo ">> Removing conflicting packages…"
  apt remove -y docker.io docker-compose docker-compose-v2 podman-docker containerd runc 2>/dev/null || true
fi

# --- Add Docker's official apt repo ---
echo ">> Adding Docker apt repository…"
apt update -qq
apt install -y -qq ca-certificates curl

install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

CODENAME=$(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
ARCH=$(dpkg --print-architecture)

cat > /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${CODENAME}
Components: stable
Architectures: ${ARCH}
Signed-By: /etc/apt/keyrings/docker.asc
EOF

# --- Install Docker Engine + Compose plugin ---
echo ">> Installing Docker Engine, Buildx, Compose plugin…"
apt update -qq
apt install -y -qq docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# --- Enable & start ---
systemctl enable --now docker

# --- Verify ---
echo ""
echo "─────────────────────────────────────────"
docker version --format '{{.Server.Version}}' 2>/dev/null && \
  echo "Docker Engine: OK" || echo "Docker Engine: FAILED"
docker compose version 2>/dev/null && \
  echo "Docker Compose: OK" || echo "Docker Compose: FAILED"
echo "─────────────────────────────────────────"

# --- Optional: add current user to docker group ---
if [[ -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]]; then
  read -rp "Add ${SUDO_USER} to docker group (no sudo needed)? [y/N] " ans
  if [[ "${ans,,}" == "y" ]]; then
    usermod -aG docker "${SUDO_USER}"
    echo "Done. Log out and back in (or run: newgrp docker) to apply."
  fi
fi

echo "Install complete."   
