FROM node:22-alpine AS builder
WORKDIR /app
RUN apk add --no-cache openssl
COPY package*.json ./
RUN npm ci --ignore-scripts
COPY prisma ./prisma
RUN npx prisma generate
COPY nest-cli.json tsconfig.json ./
COPY src ./src
COPY scripts ./scripts
RUN npx nest build && node scripts/copy-prisma-client.cjs && npm prune --omit=dev --ignore-scripts

FROM node:22-alpine
ENV NODE_ENV=production
ENV PORT=10000
ENV FILE_SCANNER_HOST=127.0.0.1
ENV FILE_SCANNER_PORT=3310
ENV FILE_SCANNER_EMBEDDED=true
WORKDIR /app
RUN apk add --no-cache openssl ca-certificates clamav-daemon freshclam tini \
    && mkdir -p /var/lib/clamav /run/clamav \
    && chown -R node:node /var/lib/clamav /run/clamav
COPY --from=builder --chown=node:node /app/node_modules ./node_modules
COPY --from=builder --chown=node:node /app/dist ./dist
COPY --from=builder --chown=node:node /app/prisma ./prisma
COPY --from=builder --chown=node:node /app/scripts ./scripts
COPY --chown=node:node package.json start.sh ./
COPY --chown=node:node config/ ./config/
USER node
EXPOSE 10000
ENTRYPOINT ["/sbin/tini", "-g", "--"]
CMD ["sh", "./start.sh"]
