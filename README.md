# Stoat

Monorepo for self-hosting [Stoat](https://github.com/revoltchat), combining the backend (Rust), frontend (TypeScript/SolidJS), and deployment configuration into a single repository.

## Structure

```
├── backend/         Rust workspace: API, events, file server, proxies, daemons
├── frontend/        TypeScript/SolidJS web client (pnpm monorepo)
├── compose.yml      Production Docker Compose (builds from source)
├── compose.dev.yml  Infrastructure-only compose for native development
├── Caddyfile        Reverse proxy routing
├── Makefile         Build commands
└── migrations/      Database migration scripts
```

## Quick Start

```bash
# Generate config for your domain
make config DOMAIN=your.domain

# Build all images (compiles backend + frontend)
make build

# Start everything
make up
```

## Development

For faster iteration, run infrastructure in Docker and services natively:

```bash
# Start databases, Redis, RabbitMQ, MinIO, mock SMTP
make dev

# In another terminal — run backend services:
cd backend
cargo run --bin revolt-delta     # API server on :14702
cargo run --bin revolt-bonfire   # Events on :14703

# In another terminal — run frontend:
cd frontend
pnpm install
pnpm --filter stoat.js build
pnpm --filter client exec vite --host   # Dev server on :5173
```

## Build Details

The backend compiles as a single Rust workspace. A base Docker image containing all binaries is built first, then lightweight per-service images extract their specific binary:

```bash
make build-base       # Compile entire Rust workspace → stoat-base:local
make build-services   # Build per-service images from base
```
