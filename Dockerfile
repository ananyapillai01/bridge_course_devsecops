FROM oven/bun:1-alpine AS deps
WORKDIR /app
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile --production

FROM oven/bun:1-alpine
LABEL org.opencontainers.image.source="https://github.com/ananyapillai01/bridge_course_devsecops"
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY package.json bun.lock ./
COPY src ./src
COPY lessons ./lessons
COPY cases ./cases
COPY views ./views
COPY public ./public
USER bun
ENV NODE_ENV=production PORT=3000
EXPOSE 3000
HEALTHCHECK CMD wget -qO- "http://127.0.0.1:${PORT:-3000}/health" || exit 1
CMD ["bun", "src/server.js"]
