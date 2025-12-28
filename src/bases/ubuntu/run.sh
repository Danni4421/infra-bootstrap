#!/usr/bin/env bash

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS_DIR="$SCRIPT_DIR/scripts"

echo "Starting Ubuntu Base Setup..."

[[ $EUID -eq 0 ]] || { echo "Must run as root"; exit 1; }

for script in "$SCRIPTS_DIR"/[0-9]*_*.sh; do
    [ -f "$script" ] || continue
    
    echo "Running: $(basename "$script")"
    bash "$script" || {
        echo "Failed: $(basename "$script")"
        exit 1
    }
done

echo "Setup completed successfully!"