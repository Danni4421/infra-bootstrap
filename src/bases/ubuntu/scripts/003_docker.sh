#!/usr/bin/env bash
set -Eeuo pipefail

log() {
    echo "[INIT][Docker] $*"
}

error() {
    echo "[ERROR] $*" >&2
    exit 1
}

log "Installing Docker Engine"

# Must be run as root
if [[ $EUID -ne 0 ]]; then
    error "This script must be run as root"
fi

# Remove old Docker versions if any
log "Removing old Docker packages (if any)"
apt-get remove -y docker docker-engine docker.io containerd runc || true

# Install prerequisites
log "Installing prerequisites"
apt-get update
apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# Add Docker GPG key (idempotent)
DOCKER_KEYRING="/etc/apt/keyrings/docker.gpg"
mkdir -p /etc/apt/keyrings

if [[ ! -f "$DOCKER_KEYRING" ]]; then
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
        | gpg --dearmor -o "$DOCKER_KEYRING"
    chmod a+r "$DOCKER_KEYRING"
    log "Docker GPG key added"
else
    log "Docker GPG key already exists"
fi

# Add Docker repository
DOCKER_REPO_FILE="/etc/apt/sources.list.d/docker.list"
if [[ ! -f "$DOCKER_REPO_FILE" ]]; then
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=$DOCKER_KEYRING] \
      https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" \
      > "$DOCKER_REPO_FILE"
    log "Docker repository added"
else
    log "Docker repository already exists"
fi

# Install Docker Engine
log "Installing Docker Engine"
apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Enable & start Docker
systemctl enable docker
systemctl start docker

log "Docker service enabled and started"

if [[ -n "${HOSTNAME:-}" ]] && id "$HOSTNAME" &>/dev/null; then
    usermod -aG docker "$HOSTNAME"
    log "User '$HOSTNAME' added to docker group"
fi

log "Docker installation completed successfully"
