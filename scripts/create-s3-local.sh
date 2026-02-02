#!/bin/bash
set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${GREEN}[S3]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1" >&2; }

S3_FILE="./storage/s3.txt"

if [[ ! -f "$S3_FILE" ]]; then
    error "File $S3_FILE not found"
    exit 1
fi

log "Creating S3 buckets..."

create_bucket() {
    local bucket_name="$1"
    log "Creating bucket: $bucket_name"

    if aws s3api create-bucket --bucket "$bucket_name" --endpoint-url=http://localhost:4566 --profile localstack > /dev/null; then
        log "✓ Bucket created: $bucket_name"
    else
        error "✗ Failed to create bucket: $bucket_name"
        return 1
    fi
}

while IFS= read -r bucket_name || [[ -n "$bucket_name" ]]; do
    [[ -n "$bucket_name" ]] && create_bucket "$bucket_name" &
done < "$S3_FILE"

wait
log "All S3 buckets created successfully!"
