# Usage Guide

## Installation

```bash
git clone <repo-url>
cd infra-bootstrap
cp .env.example .env
```

## Configuration

Edit `.env`:

```bash
HOSTNAME=my-server
TIMEZONE=UTC
LANGUAGE=en_US.UTF-8
```

## Execute

### Run All Scripts

```bash
chmod +x src/bases/ubuntu/run.sh
sudo ./src/bases/ubuntu/run.sh
```

### Run Individual Scripts

```bash
sudo ./src/bases/ubuntu/scripts/000_init.sh
sudo ./src/bases/ubuntu/scripts/001_acl.sh
sudo ./src/bases/ubuntu/scripts/002_ufw.sh
sudo ./src/bases/ubuntu/scripts/003_docker.sh
```

## Troubleshooting

- Ensure sudo/root access
- Check `.env` file exists
- Verify script permissions: `chmod +x script.sh`
