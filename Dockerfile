FROM node:20-bookworm-slim AS build

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY tsconfig.json tsconfig.node.json ./
COPY server ./server
RUN npm run build:server

FROM node:20-bookworm-slim AS runtime

ENV NODE_ENV=production \
    PORT=8787 \
    OCEAN_GATEWAY_HOST=0.0.0.0 \
    OCEAN_DATA_PATH=/data/runtime.json

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY --from=build /app/dist-server ./dist-server

RUN mkdir -p /data
VOLUME ["/data"]
EXPOSE 8787

CMD ["node", "dist-server/index.js"]

