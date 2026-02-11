.PHONY: build build-base build-services up down pull logs dev dev-down config clean

# Build everything: base image first, then all services
build: build-base build-services

# Build the Rust base image (compiles entire backend workspace)
build-base:
	docker build -t stoat-base:local ./backend

# Build all service images (uses stoat-base:local)
build-services:
	docker compose build

# Start all services (detached)
up:
	docker compose up -d

# Stop all services
down:
	docker compose down

# View logs (optionally: make logs SVC=api)
logs:
	docker compose logs -f $(SVC)

# Generate config for a domain: make config DOMAIN=example.com
config:
	chmod +x ./generate_config.sh
	./generate_config.sh $(DOMAIN)

# Start infrastructure only (for native development)
dev:
	docker compose -f compose.dev.yml up -d

# Stop infrastructure
dev-down:
	docker compose -f compose.dev.yml down

# Remove all data volumes
clean:
	rm -rf data/
