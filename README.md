# Infrastructure Bootstrap

Automated Ubuntu server setup and configuration.

## Quick Start

1. **Setup**

   ```bash
   cp .env.example .env
   nano .env  # Edit your settings
   ```

2. **Run**
   ```bash
   chmod +x src/bases/ubuntu/run.sh
   sudo ./src/bases/ubuntu/run.sh
   ```

## What's Included

- System initialization (hostname, timezone)
- ACL configuration
- UFW firewall setup
- Docker installation

## Configuration

Edit `.env` file:

```bash
HOSTNAME=ubuntu-server
TIMEZONE=Asia/Jakarta
LANGUAGE=en_US.UTF-8
```

## Run Individual Scripts

```bash
sudo ./src/bases/ubuntu/scripts/000_init.sh    # System init
sudo ./src/bases/ubuntu/scripts/001_acl.sh     # ACL
sudo ./src/bases/ubuntu/scripts/002_ufw.sh     # Firewall
sudo ./src/bases/ubuntu/scripts/003_docker.sh  # Docker
```

## Requirements

- Ubuntu 20.04+
- Root/sudo access
- Internet connection

## License

MIT
