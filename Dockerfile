# Node >= 26.15.1 required: CVE-2026-143945 (V8 JSON.parse memory corruption). Pinned by digest.
FROM node:26.15.1-alpine@sha256:5f34ae846dc28d3666d2929d94301a3cf79ca946c36f467525ee869dfb171e33 AS base

RUN apk update && apk upgrade && apk add --no-cache bash

# Node 25+ no longer bundles corepack
RUN npm install -g corepack && corepack enable

WORKDIR /app

COPY . .

RUN pnpm install --frozen-lockfile && \
    pnpm store prune && \
    pnpm run build

FROM base AS install

ARG PORT=8000
ENV PORT $PORT
EXPOSE $PORT

USER node

COPY ./build ./dist/build

WORKDIR /app/dist

HEALTHCHECK --interval=5s CMD node healthcheck.js

CMD [ "node", "server.js" ]
