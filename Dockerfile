# Build stage
FROM rust:1.84-bookworm AS builder

WORKDIR /app

# Install build dependencies
RUN apt-get update && apt-get install -y \
    protobuf-compiler \
    libprotobuf-dev \
    && rm -rf /var/lib/apt/lists/*

# Copy workspace files
COPY Cargo.toml Cargo.lock rust-toolchain.toml ./

# Copy all workspace members
COPY observability observability
COPY protocol protocol
COPY common common
COPY starknet starknet
COPY beaconchain beaconchain
COPY evm evm
COPY etcd etcd
COPY etcd-dbg etcd-dbg
COPY benchmark benchmark
COPY sdk sdk

# Build the starknet binary (limit jobs to reduce memory usage)
RUN CARGO_BUILD_JOBS=2 cargo build --release --package apibara-dna-starknet

# Runtime stage
FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /app/target/release/apibara-dna-starknet /usr/local/bin/

# Install curl for health checks
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*

# Copy start script
COPY start.sh /usr/local/bin/start.sh
RUN chmod +x /usr/local/bin/start.sh

EXPOSE 7007

ENTRYPOINT ["apibara-dna-starknet"]
CMD ["start", "--help"]
