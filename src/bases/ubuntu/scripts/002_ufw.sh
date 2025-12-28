#!/usr/bin/env bash
set -Eeuo pipefail

log() {
    echo "[INIT][Firewall] $*"
}

error() {
    echo "[ERROR] $*" >&2
    exit 1
}

log "Firewall and kernel hardening"

# Pastikan ufw terpasang
if ! command -v ufw &>/dev/null; then
    log "UFW not found, installing..."
    apt-get update
    apt-get install -y ufw
fi

# Default policies
ufw default deny incoming
ufw default allow outgoing

# Allow SSH (aman untuk remote)
if ! ufw status | grep -qw OpenSSH; then
    ufw allow OpenSSH
    log "Allowed OpenSSH"
fi

# Allow HTTP & HTTPS
for port in 80 443; do
    if ! ufw status | grep -qw "$port"; then
        ufw allow "$port"
        log "Allowed port $port"
    fi
done

# Enable UFW jika belum aktif
if ! ufw status | grep -qw active; then
    ufw --force enable
    log "UFW enabled"
else
    log "UFW already active"
fi

SYSCTL_FILE="/etc/sysctl.d/99-hardening.conf"

log "Applying kernel hardening parameters"

cat > "$SYSCTL_FILE" <<'EOF'
# Network hardening
net.ipv4.tcp_syncookies = 1
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0

# Kernel information restrictions
kernel.dmesg_restrict = 1
kernel.kptr_restrict = 2
EOF

# Apply sysctl settings
sysctl --system

log "Firewall and kernel hardening completed"
