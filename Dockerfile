# Stage 1: Install production dependencies
FROM oven/bun:1.4.5-alpine AS build

WORKDIR /app

COPY package.json bun.lock ./

RUN bun install --frozen-lockfile --production

# Stage 2: Clean production runtime
FROM oven/bun:1.4.5-alpine AS runtime

WORKDIR /app

# Copy production dependencies
COPY --from=build --chown=bun:bun /app/node_modules ./node_modules

# Copy application files
COPY --chown=bun:bun package.json ./
COPY --chown=bun:bun src/ ./src/
COPY --chown=bun:bun views/ ./views/
COPY --chown=bun:bun public/ ./public/
COPY --chown=bun:bun lessons/ ./lessons/
COPY --chown=bun:bun cases/ ./cases/

ENV NODE_ENV=production
ENV HOST=0.0.0.0
ENV PORT=3000

USER bun

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD bun -e 'fetch("http://127.0.0.1:3000/health").then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))'

CMD ["bun", "src/server.js"]
