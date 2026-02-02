#!/bin/bash
set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${GREEN}[SES]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1" >&2; }

SES_FILE="./emails/ses.txt"

if [[ ! -f "$SES_FILE" ]]; then
    error "File $SES_FILE not found"
    exit 1
fi

log "Creating SES..."


create_ses() {
    local email_provider="$1"
    log "Creating ses: $email_provider"

    if aws ses verify-email-identity --email-address "$email_provider" --endpoint-url=http://localhost:4566 --region us-east-1 --profile localstack > /dev/null; then
        log "✓ SES created: $email_provider"
    else
        error "✗ Failed to email provider: $email_provider"
        return 1
    fi
}

while IFS= read -r email_provider || [[ -n "$email_provider" ]]; do
    [[ -n "$email_provider" ]] && create_ses "$email_provider" &
done < "$SES_FILE"

wait
log "All SES email providers created successfully!"
