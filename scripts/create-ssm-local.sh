#!/bin/bash
set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${GREEN}[SSM]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1" >&2; }

PARAMETERS_DIR="./parameters"

if [[ ! -d "$PARAMETERS_DIR" ]]; then
    error "Directory $PARAMETERS_DIR not found"
    exit 1
fi

log "Creating SSM parameters..."

create_parameter() {
    local file_path="$1"
    local param_name=$(basename "$file_path")
    local param_value

    if ! param_value=$(cat "$file_path"); then
        error "Failed to read file: $file_path"
        return 1
    fi

    log "Creating parameter: $param_name"

    if aws ssm put-parameter \
        --name "$param_name" \
        --type "String" \
        --value "$param_value" \
        --region us-east-1 \
        --overwrite \
        --endpoint-url=http://localhost:4566 \
        --profile localstack > /dev/null; then
        log "✓ Parameter created: $param_name"
    else
        error "✗ Failed to create parameter: $param_name"
        return 1
    fi
}

for file in "$PARAMETERS_DIR"/*; do
    [[ -f "$file" ]] && create_parameter "$file" &
done

wait
log "All SSM parameters created successfully!"
