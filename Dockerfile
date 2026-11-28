# syntax=docker/dockerfile:1
FROM node:22-bookworm-slim AS tooling
WORKDIR /workspace
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates python3 make g++ \
    && rm -rf /var/lib/apt/lists/*

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY server/package.json server/
COPY shared/package.json shared/
COPY web/package.json web/
RUN npm install --global "$(node -p 'require("./package.json").packageManager')"

FROM tooling AS api-build
RUN pnpm --filter @ai-panel/server... install --prod --frozen-lockfile
COPY server/tsconfig.json server/
COPY server/src/ server/src/
COPY shared/schemas/ shared/schemas/

FROM node:22-bookworm-slim AS api
WORKDIR /app/server
ENV NODE_ENV=production \
    HOST=0.0.0.0 \
    AI_PANEL_DB=/app/data/app.db
COPY --from=api-build --chown=node:node /workspace/server ./
COPY --from=api-build --chown=node:node /workspace/node_modules /app/node_modules/
COPY --from=api-build --chown=node:node /workspace/shared /app/shared/
COPY tsconfig.base.json /app/
RUN install -d -o node -g node /app/data
USER node
EXPOSE 8787
CMD ["node", "--import", "tsx", "src/index.ts"]

FROM tooling AS web-build
RUN pnpm --filter @ai-panel/web... install --frozen-lockfile
COPY tsconfig.base.json ./
COPY shared/schemas/ shared/schemas/
COPY web/index.html web/tsconfig.json web/vite.config.ts web/
COPY web/src/ web/src/
RUN pnpm -C web build

FROM nginx:stable-alpine AS web
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=web-build /workspace/web/dist/ /usr/share/nginx/html/
