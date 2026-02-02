#!/bin/bash
set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${GREEN}[QUEUES]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1" >&2; }

SQS_FILE="./queues/sqs.txt"

if [[ ! -f "$SQS_FILE" ]]; then
    error "File $SQS_FILE not found"
    exit 1
fi

log "Creating SQS queues..."

create_queue() {
    local queue_name="$1"
    log "Creating queue: $queue_name"

    local cmd_args=(--endpoint-url=http://localhost:4566 sqs create-queue --queue-name "$queue_name" --region us-east-1 --profile localstack)

    if [[ "$queue_name" == *".fifo"* ]]; then
        cmd_args+=(--attributes FifoQueue=true,ContentBasedDeduplication=true)
    fi

    if aws "${cmd_args[@]}" > /dev/null; then
        log "✓ Queue created: $queue_name"
    else
        error "✗ Failed to create queue: $queue_name"
        return 1
    fi
}

while IFS= read -r queue_name || [[ -n "$queue_name" ]]; do
    [[ -n "$queue_name" ]] && create_queue "$queue_name" &
done < "$SQS_FILE"

wait

log "All SQS queues created successfully!"
