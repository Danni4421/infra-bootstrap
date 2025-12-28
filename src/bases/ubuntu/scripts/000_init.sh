#!/usr/bin/env bash
set -Eeuo pipefail

log() {
    echo "[Ubuntu Base Init] $*"
}

error() {
    echo "[ERROR] $*" >&2
    exit 1
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$SCRIPT_DIR/../../../../env.sh"

log "Initializing Ubuntu Base Image"
log "System update and base package installation..."

# Update system
apt-get update
apt-get upgrade -y

log "System packages updated successfully."

# Load environment variables
if [[ -f "$ENV_FILE" ]]; then
    source "$ENV_FILE"
    log "Loaded environment variables from env.sh"
else
    error "env.sh not found at $ENV_FILE"
fi

# Defaults (only if not provided by env.sh)
HOSTNAME="${HOSTNAME:-ubuntu-base}"
TIMEZONE="${TIMEZONE:-UTC}"

# Sanity checks
[[ -n "$HOSTNAME" ]] || error "HOSTNAME cannot be empty"
[[ -n "$TIMEZONE" ]] || error "TIMEZONE cannot be empty"

# Set hostname
log "Setting hostname to '$HOSTNAME'"
hostnamectl set-hostname "$HOSTNAME"

# Set timezone
log "Setting timezone to '$TIMEZONE'"
timedatectl set-timezone "$TIMEZONE"

log "Base image initialization completed successfully."
