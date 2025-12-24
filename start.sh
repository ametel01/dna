#!/bin/bash
set -e

# Wait for etcd to be ready
echo "Waiting for etcd at ${DNA_ETCD_ENDPOINTS}..."
max_retries=30
retry_count=0

while [ $retry_count -lt $max_retries ]; do
    if curl -s "${DNA_ETCD_ENDPOINTS}/health" > /dev/null 2>&1; then
        echo "etcd is ready"
        break
    fi
    echo "Waiting for etcd... (attempt $((retry_count + 1))/$max_retries)"
    sleep 2
    retry_count=$((retry_count + 1))
done

if [ $retry_count -eq $max_retries ]; then
    echo "Warning: Could not verify etcd health, proceeding anyway..."
fi

# Start DNA server with configured options
exec apibara-dna-starknet start \
    --rpc "${STARKNET_RPC_URL}" \
    --rpc.timeout-sec "${RPC_TIMEOUT_SEC:-60}" \
    --etcd.endpoints "${DNA_ETCD_ENDPOINTS}" \
    --etcd.prefix "${DNA_ETCD_PREFIX:-/dna/starknet}" \
    --s3.bucket "${DNA_S3_BUCKET}" \
    --s3.endpoint "${DNA_S3_ENDPOINT}" \
    --s3.region "${DNA_S3_REGION:-us-east-1}" \
    --server.address "0.0.0.0:${PORT:-7007}" \
    ${DNA_EXTRA_ARGS:-}
