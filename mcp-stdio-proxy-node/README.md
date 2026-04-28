# MCP Stdio-to-HTTP Proxy

Generic proxy that wraps any MCP stdio-based server and exposes it over Streamable HTTP (or SSE). This eliminates the need to bundle MCP server dependencies into the LiteLLM container image — each MCP server runs as an independent pod accessible via HTTP.

## Architecture

```
┌─────────────┐    Streamable HTTP      ┌──────────────────────────────┐
│   LiteLLM   │ ───────────────────────► │  MCP Proxy Pod               │
│   (no MCP   │   POST /mcp             │  ┌─────────┐                │
│   packages) │                         │  │mcp-proxy│──stdio──►MCP   │
└─────────────┘                         │  └─────────┘    server      │
                                        └──────────────────────────────┘
```

**Before (custom image):** LiteLLM image bundles Node.js, npm, and every MCP server package → large image, slow builds, tight coupling.

**After (proxy pattern):** LiteLLM uses the stock image and calls MCP servers over HTTP → small images, independent deployments, no custom build required.

## Examples

This directory contains two proxy implementations:

| Directory | Proxy Tool | Language | Use Case |
|-----------|-----------|----------|----------|
| [`./`](.) (root) | [supergateway](https://github.com/supercorp-ai/supergateway) | Node.js | Node.js MCP servers (e.g. `@pollinations/model-context-protocol`) |
| [`./python/`](python/) | [mcp-proxy](https://github.com/sparfenyuk/mcp-proxy) | Python | Python MCP servers (e.g. `skillz`) |

Choose the proxy that matches your MCP server's runtime to keep images small.

## Quick Start

### Local (Docker Compose)

```bash
cd mcp-stdio-proxy
docker compose up --build
```

The Pollinations MCP server is available at `http://localhost:8000/mcp`.

### Kubernetes

```bash
kubectl apply -k mcp-stdio-proxy/k8s/
```

LiteLLM connects to `http://mcp-proxy-pollinations.mcp-servers.svc.cluster.local:8000/mcp`.

## LiteLLM Configuration

Once deployed, configure LiteLLM to use `sse` transport pointing to the proxy service instead of `stdio`:

```yaml
# In your LiteLLM MCP server config (Terraform tfvars or litellm_config.yaml)
mcp_servers:
  pollinations:
    transport: http
    url: http://mcp-proxy-pollinations.mcp-servers.svc.cluster.local:8000/mcp
    description: "Pollinations AI image/text generation via MCP proxy"
```

For the Terraform `litellm_mcp_servers` variable:

```hcl
litellm_mcp_servers = {
  pollinations = {
    transport   = "http"
    url         = "http://mcp-proxy-pollinations.mcp-servers.svc.cluster.local:8000/mcp"
    description = "Pollinations AI image/text generation via MCP proxy"
    # stdio fields are no longer needed
    command = ""
    args    = []
    env     = {}
  }
}
```

## Adding a New MCP Server

1. **Build the image** with the desired MCP package(s):

```bash
docker build \
  --build-arg MCP_PACKAGES="tavily-mcp" \
  -t mcp-proxy-tavily:latest .
```

2. **Duplicate and update the K8s manifests** — rename resources and set environment variables:

```yaml
env:
  - name: MCP_COMMAND
    value: "tavily-mcp"
  - name: TAVILY_API_KEY
    valueFrom:
      secretKeyRef:
        name: mcp-tavily-secrets
        key: api-key
```

3. **Update LiteLLM config** to point to the new service URL.

## Configuration Reference

### Build Args

| Arg | Default | Description |
|-----|---------|-------------|
| `MCP_PACKAGES` | `@pollinations/model-context-protocol` | Space-separated npm packages to install |

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `MCP_COMMAND` | `pollinations-mcp` | The stdio command to wrap |
| `MCP_ARGS` | (empty) | Additional supergateway arguments |
| `MCP_PORT` | `8000` | Port to listen on |
| `MCP_TRANSPORT` | `streamableHttp` | Output transport: `sse` or `streamableHttp` |
| `MCP_LOG_LEVEL` | `info` | Log level: `debug`, `info`, or `none` |

### Endpoints

| Endpoint | Description |
|----------|-------------|
| `POST /mcp` | Streamable HTTP endpoint (default) |
| `GET /sse` | SSE subscription (when `MCP_TRANSPORT=sse`) |
| `POST /message` | Send MCP messages (when `MCP_TRANSPORT=sse`) |
| `GET /healthz` | Health check |

## Network Policy

The included `NetworkPolicy` restricts ingress to pods from the `litellm` namespace only. Update the namespace selector in [k8s/networkpolicy.yaml](k8s/networkpolicy.yaml) or [python/k8s/networkpolicy.yaml](python/k8s/networkpolicy.yaml) if your LiteLLM deployment uses a different namespace.

---

## Python Example: skillz via mcp-proxy

The [`python/`](python/) directory uses [mcp-proxy](https://github.com/sparfenyuk/mcp-proxy) — a pure-Python stdio↔HTTP bridge. This is ideal for Python MCP servers since it avoids pulling in Node.js.

### Quick Start

```bash
cd mcp-stdio-proxy/python
docker compose up --build
```

The skillz MCP server is available at `http://localhost:8000/mcp` (Streamable HTTP) and `http://localhost:8000/sse` (SSE fallback).

### Kubernetes

```bash
kubectl apply -k mcp-stdio-proxy/python/k8s/
```

### LiteLLM Configuration

```yaml
mcp_servers:
  skillz:
    transport: http
    url: http://mcp-proxy-skillz.mcp-servers.svc.cluster.local:8000/mcp
    description: "Skillz creative brief generator via MCP proxy"
```

```hcl
litellm_mcp_servers = {
  skillz = {
    transport   = "http"
    url         = "http://mcp-proxy-skillz.mcp-servers.svc.cluster.local:8000/mcp"
    description = "Skillz creative brief generator via MCP proxy"
    command     = ""
    args        = []
    env         = {}
  }
}
```

### Adapting for Other Python MCP Servers

Edit the Dockerfile to install a different package and change the entrypoint command:

```dockerfile
RUN pip install --no-cache-dir mcp-server-fetch

ENTRYPOINT ["catatonit", "--", "mcp-proxy", \
    "--host", "0.0.0.0", \
    "--port", "8000", \
    "--pass-environment", \
    "--allow-origin", "*", \
    "--stateless", \
    "mcp-server-fetch"]
```
