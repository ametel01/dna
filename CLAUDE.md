# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build Commands

This project uses Nix for reproducible builds. Enter the development environment first:

```bash
nix develop
```

Then use standard Cargo commands:

```bash
cargo build                    # Build all crates
cargo build -p apibara-dna-starknet  # Build specific crate
cargo build --release          # Release build
```

Or build with Nix directly:

```bash
nix build .#all-crates         # Build all workspace crates
```

## Testing

**Unit tests:**
```bash
cargo test --lib               # Run all unit tests
cargo test --lib test_name     # Run specific test
cargo test -p crate-name       # Run tests for specific crate
nix build .#unit-tests         # Run in CI environment
```

**Integration tests** (require Docker):
```bash
nix build .#integration-tests-archive
nix develop .#integration -c run-integration-tests
```

Note: The CI profile excludes `test_ingestion_service` binary test.

## Linting & Formatting

```bash
cargo fmt                      # Format code
cargo fmt --check              # Check formatting
cargo clippy --all             # Run lints
nix flake check                # Run all checks (fmt + clippy)
```

## Architecture

Apibara DNA is a protocol for streaming blockchain data. The workspace contains:

**Core Infrastructure:**
- `protocol` - gRPC/Protobuf definitions for the DNA streaming protocol (chain-agnostic with chain-specific extensions)
- `common` - Shared indexing infrastructure: block storage, caching, segment management, data filtering, gRPC server implementation
- `observability` - OpenTelemetry tracing integration
- `etcd` - Distributed coordination wrapper for cluster deployments
- `sdk` - Rust client library for connecting to DNA services

**Chain-Specific DNA Servers** (all expose port 7007):
- `beaconchain` - Beacon Chain indexer (uses alloy-rpc-types-beacon)
- `evm` - EVM/Ethereum server (uses alloy provider with trace-api)
- `starknet` - Starknet L2 server (uses starknet RPC client)

**Binaries:**
- `apibara-dna-beaconchain`
- `apibara-dna-evm`
- `apibara-dna-starknet`
- `apibara-benchmark`

Each DNA server implements chain-specific ingestion and filtering logic using the shared `common` crate infrastructure.

## Commit Style

Prefix commits with the crate name:
```
starknet: add support for new field
evm: fix block parsing issue
common: refactor storage layer
```

DO NOT MENTION CLAUDE CODE IN COMMIT MESSAGES

Omit prefix for CI/build system changes. Use `git commit --amend` while developing to keep history clean.
