# Build Stage
FROM node:22-slim AS builder
WORKDIR /app

RUN corepack enable && corepack prepare pnpm@10.28.1 --activate

# Install dependencies first (cache layer)
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml .npmrc ./
COPY packages/stoat.js/package.json ./packages/stoat.js/
COPY packages/js-lingui-solid/package.json ./packages/js-lingui-solid/
COPY packages/solid-livekit-components/package.json ./packages/solid-livekit-components/
COPY packages/client/package.json ./packages/client/
RUN pnpm install --frozen-lockfile

# Copy source
COPY packages/ ./packages/

# Build workspace dependencies
RUN pnpm --filter stoat.js build
RUN pnpm --filter solid-livekit-components build
RUN pnpm --filter @lingui-solid/babel-plugin-lingui-macro build
RUN pnpm --filter @lingui-solid/babel-plugin-extract-messages build

# Copy and prepare client assets
RUN pnpm --filter client exec node scripts/copyAssets.mjs

# Compile i18n
RUN pnpm --filter client exec lingui compile --typescript

# Build the web client
RUN pnpm --filter client exec vite build

# Runtime Stage
FROM caddy:2-alpine
COPY --from=builder /app/packages/client/dist /srv
COPY <<'CADDYFILE' /etc/caddy/Caddyfile
:5000 {
    root * /srv
    file_server
    try_files {path} /index.html
}
CADDYFILE

EXPOSE 5000
