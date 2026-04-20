# =============================================================================
# MCP Stdio-to-HTTP Proxy (Python / mcp-proxy)
# =============================================================================
# Extends the official mcp-proxy container image to wrap Python-based MCP
# stdio servers and expose them over Streamable HTTP (or SSE).
#
# Uses https://github.com/sparfenyuk/mcp-proxy — a pure-Python bridge
# between stdio and HTTP transports. This is ideal for Python MCP servers
# like skillz that don't need Node.js.
#
# Build:
#   docker build -t mcp-proxy-skillz:latest .
#
# Run:
#   docker run -p 8000:8000 mcp-proxy-skillz:latest
#
# The MCP endpoint is available at:
#   POST http://localhost:8000/mcp   (Streamable HTTP)
#   GET  http://localhost:8000/sse   (SSE fallback)
# =============================================================================

FROM ghcr.io/sparfenyuk/mcp-proxy:latest

# The base image is Alpine + Python. Install pip and the target MCP server.
USER root

RUN python3 -m ensurepip && \
    pip install --no-cache-dir skillz

# Create skill directory and copy skill definition
RUN mkdir -p /app/.skillz/creative-brief
COPY SKILL.md /app/.skillz/creative-brief/SKILL.md

# Switch back to non-root (the base image uses catatonit as init)
USER nobody

ENV MCP_PORT=8000 \
    MCP_HOST=0.0.0.0

EXPOSE ${MCP_PORT}

# mcp-proxy in "SSE to stdio" mode:
#   --host / --port  = listen address
#   --pass-environment = forward env vars to the spawned stdio process
#   --allow-origin "*" = enable CORS for any origin
#   --stateless = stateless streamable HTTP mode
#   skillz = the stdio MCP command to wrap
ENTRYPOINT ["catatonit", "--", "mcp-proxy", \
    "--host", "0.0.0.0", \
    "--port", "8000", \
    "--pass-environment", \
    "--allow-origin", "*", \
    "--stateless", \
    "skillz"]
