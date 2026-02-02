#!/bin/bash
set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${GREEN}[SNS]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1" >&2; }

log "Creating SNS..."

create_sns() {
    if aws sns create-topic --name localstack-topic --endpoint-url=http://localhost:4566 --region us-east-1 --profile localstack > /dev/null; then
        aws sns set-topic-attributes \
         --topic-arn arn:aws:sns:us-east-1:000000000000:localstack-topic \
         --attribute-name DisplayName \
         --attribute-value MyTopicDisplayName

         awsl sns set-subscription-attributes \
            --subscription-arn arn:aws:sns:us-east-1:000000000000:test-topic:b6f5e924-dbb3-41c9-aa3b-589dbae0cfff \
            --attribute-name RawMessageDelivery --attribute-value true

        log "✓ SNS created: $provider"
    else
        error "✗ Failed to email provider: $provider"
        return 1
    fi
}

create_sns
wait
log "All SNS created successfully!"
