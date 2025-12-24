# Railway Deployment Guide

Deploy Apibara DNA Starknet on Railway with etcd for coordination.

## Architecture

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│   DNA Server    │────▶│      etcd       │     │   S3/MinIO      │
│   (Starknet)    │     │  (coordination) │     │   (storage)     │
└─────────────────┘     └─────────────────┘     └─────────────────┘
         │
         ▼
┌─────────────────┐
│  Starknet RPC   │
│   (external)    │
└─────────────────┘
```

## Quick Start

### 1. Deploy etcd

Create a new Railway service using Docker:
- **Image**: `bitnami/etcd:latest`
- **Port**: 2379

**Environment variables:**
```
ALLOW_NONE_AUTHENTICATION=yes
ETCD_ADVERTISE_CLIENT_URLS=http://0.0.0.0:2379
ETCD_LISTEN_CLIENT_URLS=http://0.0.0.0:2379
```

### 2. Deploy DNA Server

Deploy this repo and set these environment variables:

**Required:**
```
STARKNET_RPC_URL=https://your-starknet-rpc.com
DNA_ETCD_ENDPOINTS=http://etcd.railway.internal:2379
DNA_S3_BUCKET=your-bucket-name
DNA_S3_ENDPOINT=https://your-s3-endpoint.com
AWS_ACCESS_KEY_ID=your-key
AWS_SECRET_ACCESS_KEY=your-secret
```

**Optional:**
```
DNA_ETCD_PREFIX=/dna/starknet
DNA_S3_REGION=us-east-1
RPC_TIMEOUT_SEC=60
PORT=7007
DNA_EXTRA_ARGS=--starknet.no-ingest-pending
```

### 3. Connect Indexer

Set your indexer's DNA URL to the internal Railway address:
```
DNA_URL=apibara-dna-starknet.railway.internal:7007
```

## Troubleshooting

### etcd timeouts / "failed to keep lock alive"

1. **Increase etcd resources** - etcd needs stable CPU and memory
2. **Check internal networking** - ensure services are in the same Railway project
3. **Verify etcd is healthy**:
   ```bash
   grpcurl -plaintext etcd.railway.internal:2379 etcdserverpb.Maintenance/Status
   ```

### Connection refused

1. Verify the port matches (default: 7007 for DNA, 2379 for etcd)
2. Check service logs in Railway dashboard
3. Ensure both services are deployed and healthy

### High memory usage

DNA caches block data. Configure the file cache:
```
DNA_EXTRA_ARGS=--cache.max-size-bytes 536870912
```

## Production Recommendations

1. **Use Railway volumes** for etcd data persistence
2. **Set resource limits** - DNA: 2GB+ RAM, etcd: 512MB+ RAM
3. **Enable etcd authentication** for security:
   ```
   DNA_ETCD_USER=dna
   DNA_ETCD_PASSWORD=your-secure-password
   ```
4. **Use a dedicated Starknet RPC** with good rate limits
5. **Monitor with Railway metrics** for CPU/memory bottlenecks
