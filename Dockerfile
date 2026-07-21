# syntax=docker/dockerfile:1

# ---- Build stage ----
FROM node:20 AS builder

WORKDIR /app

# Copy manifests first to leverage Docker layer caching for dependencies.
COPY package.json package-lock.json ./
COPY packages/server/package.json packages/server/
COPY packages/client/package.json packages/client/

RUN npm ci

# Copy sources and build both workspaces.
COPY . .
RUN npm run build

# Drop dev dependencies from the hoisted node_modules.
RUN npm prune --omit=dev

# ---- Runtime stage ----
FROM node:20-slim

ENV NODE_ENV=production \
    PORT=3080

WORKDIR /app

# Copy production deps and the built workspace, preserving the layout the
# server expects (packages/server/dist -> ../../client/dist).
COPY --from=builder --chown=node:node /app/node_modules ./node_modules
COPY --from=builder --chown=node:node /app/package.json ./package.json
COPY --from=builder --chown=node:node /app/packages/server/package.json ./packages/server/package.json
COPY --from=builder --chown=node:node /app/packages/server/dist ./packages/server/dist
COPY --from=builder --chown=node:node /app/packages/client/dist ./packages/client/dist

# Run as the unprivileged user that ships with the node image.
USER node

EXPOSE 3080

CMD ["node", "packages/server/dist/index.js"]
