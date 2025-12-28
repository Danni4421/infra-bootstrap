#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$SCRIPT_DIR/../../../../env.sh"

log() {
    echo "[SSH ACL Configuration] $*"
}

error() {
    echo "[ERROR] $*" >&2
    exit 1
}

# Load environment variables
if [[ -f "$ENV_FILE" ]]; then
    source "$ENV_FILE"
    log "Loaded environment variables from env.sh"
else
    error "env.sh not found at $ENV_FILE"
fi

# Sanity check
: "${HOSTNAME:?HOSTNAME environment variable is not set}"

log "Setting up SSH ACLs..."

# Ensure user exists
if id -u "$HOSTNAME" &>/dev/null; then
    log "User '$HOSTNAME' already exists."
else
    log "User '$HOSTNAME' does not exist. Creating user..."
    useradd -m -s /bin/bash "$HOSTNAME"
fi

SSHD_CONFIG="/etc/ssh/sshd_config"

# Backup SSH config before modifying
if [[ ! -f "${SSHD_CONFIG}.bak" ]]; then
    cp "$SSHD_CONFIG" "${SSHD_CONFIG}.bak"
    log "Backup created: ${SSHD_CONFIG}.bak"
fi

# Harden SSH configuration
sed -i \
    -e 's/^[#[:space:]]*PasswordAuthentication.*/PasswordAuthentication no/' \
    -e 's/^[#[:space:]]*PermitRootLogin.*/PermitRootLogin no/' \
    "$SSHD_CONFIG"

# Validate SSH configuration before restart
if sshd -t; then
    systemctl restart sshd
    log "SSHD restarted successfully."
else
    error "SSHD configuration test failed. Not restarting."
fi
