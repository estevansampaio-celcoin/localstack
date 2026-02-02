#!/bin/bash
GREEN='\033[0;32m'

log() { echo -e "${GREEN}[STARTUP]${NC} $1"; }

log "Starting up..."

log "Pulling latest project version"
git pull origin main

log "Starting docker-compose..."
docker compose up -d

echo "Setting up aws localstack..."
if [ ! -d ~/.aws ]; then
  mkdir -p ~/.aws
fi

if ! grep -q "\[profile localstack\]" ~/.aws/config; then
  echo -e "[profile localstack]\nregion=us-east-1\noutput=json\nendpoint_url=http://localhost:4566" >> ~/.aws/config
fi

if ! grep -q "\[localstack\]" ~/.aws/credentials; then
  echo -e "[localstack]\naws_access_key_id=localstack\naws_secret_access_key=localstack" >> ~/.aws/credentials
fi

ensure_permissions() {
    log "Checking script permissions..."
    local scripts=(
        "scripts/create-queues-local.sh"
        "scripts/create-s3-local.sh"
        "scripts/create-ssm-local.sh"
        "scripts/create-ses-local.sh",
        "scripts/create-sns-local.sh"
    )

    for script in "${scripts[@]}"; do
        if [[ -f "$script" && ! -x "$script" ]]; then
            log "Setting execute permission for $script"
            chmod +x "$script"
        fi
    done
}

ensure_permissions
{
    ./scripts/create-queues-local.sh
} &
{
    ./scripts/create-s3-local.sh
} &
{
    ./scripts/create-sns-local.sh
} &
{
    ./scripts/create-ses-local.sh
} &


wait

log "Startup completed successfully!"
