FROM node:22-alpine AS builder
WORKDIR /app

COPY . .
RUN npm install --legacy-peer-deps

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV NODE_OPTIONS="--max-old-space-size=7168"
ENV NEXT_BUILD_WORKERS=1
ENV NEXT_PRIVATE_MAX_WORKERS=1
ENV NEXT_CPU_COUNT=1
ENV OMNIROUTE_USE_TURBOPACK=0

RUN npm run build

FROM node:22-alpine AS runner
WORKDIR /app

ENV NODE_ENV=production
ENV PORT=10000

COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static
COPY --from=builder /app/public ./public

EXPOSE 10000

CMD ["node", "server.js"]
