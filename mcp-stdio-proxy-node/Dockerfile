# =============================================================================
# MCP Stdio-to-HTTP Proxy
# =============================================================================
# Generic proxy image that wraps any MCP stdio server and exposes it over
# HTTP (SSE or Streamable HTTP) using supergateway.
#
# This avoids the need to bake MCP server dependencies into the LiteLLM
# image. Instead, each MCP server runs as a separate pod accessible via HTTP.
#
# Build args:
#   MCP_PACKAGES - Space-separated npm packages to install (MCP servers)
#
# Runtime env vars:
#   MCP_COMMAND       - The stdio command to wrap (e.g. "pollinations-mcp")
#   MCP_ARGS          - Additional args for supergateway (optional)
#   MCP_PORT          - Port to listen on (default: 8000)
#   MCP_TRANSPORT     - Output transport: sse | streamableHttp (default: streamableHttp)
#   MCP_LOG_LEVEL     - Log level: debug | info | none (default: info)
#
# Example build:
#   docker build \
#     --build-arg MCP_PACKAGES="@pollinations/model-context-protocol" \
#     -t mcp-proxy-pollinations:latest .
#
# Example run:
#   docker run -p 8000:8000 \
#     -e MCP_COMMAND="pollinations-mcp" \  
#     mcp-proxy-pollinations:latest
# =============================================================================

FROM node:22-alpine AS base

LABEL maintainer="Reinvention.AI Platform Team"
LABEL description="MCP stdio-to-HTTP proxy using supergateway"

# Build argument: which MCP server packages to install
ARG MCP_PACKAGES="@pollinations/model-context-protocol"

# Install supergateway and MCP server packages globally
RUN npm install -g supergateway ${MCP_PACKAGES} && \
    npm cache clean --force  

# Create non-root user
RUN addgroup -g 1000 -S appgroup && \
    adduser -u 1000 -S appuser -G appgroup

# Runtime configuration with sensible defaults.
ENV MCP_COMMAND="pollinations-mcp" \
    MCP_ARGS="" \
    MCP_PORT=8000 \
    MCP_TRANSPORT="streamableHttp" \
    MCP_LOG_LEVEL="info" \
    NODE_ENV=production
  
EXPOSE ${MCP_PORT}
 
USER appuser

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD wget -qO- http://localhost:${MCP_PORT}/healthz || exit 1

# Use shell form to allow env var substitution
ENTRYPOINT ["sh", "-c", "exec supergateway \
    --stdio \"${MCP_COMMAND}\" \
    --port ${MCP_PORT} \
    --outputTransport ${MCP_TRANSPORT} \
    --logLevel ${MCP_LOG_LEVEL} \
    --healthEndpoint /healthz \
    --cors \
    ${MCP_ARGS}"]
