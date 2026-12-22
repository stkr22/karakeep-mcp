# supergateway with the dependency tree pinned in gateway/package-lock.json. Its own
# stage, because the upstream image ships without npm.
FROM node:24-slim@sha256:57701ab7c5e907b8a28c043c4ae5dad66156fc2016bc05602f07d688cf2c0202 AS gateway
WORKDIR /gateway
COPY gateway/package.json gateway/package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts --no-audit --no-fund

# The official MCP server, which only speaks stdio. The workflow takes the image tag from this line.
FROM ghcr.io/karakeep-app/karakeep-mcp:0.36.0@sha256:aba9cba250c680b99ff4175fee96612d10009c7049adebecd1a44e0b39dc6126
COPY --from=gateway /gateway /gateway
USER 1000:1000
EXPOSE 8000
ENTRYPOINT ["/gateway/node_modules/.bin/supergateway", \
    "--stdio", "node /app/apps/mcp/index.js", \
    "--outputTransport", "streamableHttp", "--stateful", "--sessionTimeout", "900000", \
    "--port", "8000", "--healthEndpoint", "/healthz"]
