FROM node:24-slim AS build

WORKDIR /app

COPY package.json package-lock.json nuxt.config.ts tsconfig.json ./
RUN npm ci

COPY . .
RUN npm run build


FROM node:24-slim

ENV NODE_ENV=production\
    HOST=0.0.0.0\
    PORT=3000

WORKDIR /app

COPY --from=build --chown=node:node /app/.output ./.output

USER node

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
    CMD node -e "fetch('http://localhost:3000/').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"

CMD ["node", ".output/server/index.mjs"]