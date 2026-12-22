# karakeep-mcp

The official [Karakeep](https://github.com/karakeep-app/karakeep) MCP server over Streamable HTTP.

Upstream's image (`ghcr.io/karakeep-app/karakeep-mcp`) only speaks stdio. This one adds
[supergateway](https://github.com/supercorp-ai/supergateway) in front of it and changes nothing else.

- Image: `ghcr.io/stkr22/karakeep-mcp-http` (arm64)
- MCP endpoint: `:8000/mcp`, health: `:8000/healthz`
- Environment: `KARAKEEP_API_ADDR` and `KARAKEEP_API_KEY`, passed through to the server

The endpoint has **no authentication**: whoever can reach it acts with the configured API key.
Restrict access on the network.

## Versions

The image tag is the upstream version in the `Dockerfile`. A push to `main` builds and publishes
it, so an update of supergateway or a base image moves the same tag to a new digest: pin the digest.
Every pull request builds the image and runs `smoke-test.sh` against it.

Karakeep is licensed under the AGPL-3.0, supergateway under the MIT license.
