# ═══════════════════════════════════════════════════════════════════════════
# RIAI Docs - MkDocs Static Site
# ═══════════════════════════════════════════════════════════════════════════
# Multi-stage build: Python (mkdocs build) → nginx (serve static output)
# Follows the same pattern as canvas-web (node build → nginx).
#
# Build context: mkdocs-central/
# Expects docs-staging/ in the build context, pre-populated by CI with:
#   - Markdown files (from S3)
#   - assets/ (logo, favicon, CSS, JS including keycloak-config.js)
#   - index.md, callback/index.md
# ═══════════════════════════════════════════════════════════════════════════

# ═══════════════════════════════════════════════════════════════════════════
# Build stage - MkDocs
# ═══════════════════════════════════════════════════════════════════════════

FROM python:3.11-slim AS build

WORKDIR /build

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY mkdocs.yml .
COPY docs-staging/ /tmp/docs-staging/

RUN mkdocs build --config-file mkdocs.yml --strict

# ═══════════════════════════════════════════════════════════════════════════
# Production stage - Nginx
# ═══════════════════════════════════════════════════════════════════════════

FROM nginx:1.27-alpine AS production

# Copy custom nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy built assets (root-owned, read-only for nginx — least privilege)
COPY --from=build /build/site/ /usr/share/nginx/html/
RUN chmod -R 644 /usr/share/nginx/html && \
    find /usr/share/nginx/html -type d -exec chmod 755 {} +

# Writable dirs for nginx runtime only
RUN chown -R nginx:nginx /var/cache/nginx && \
    chown -R nginx:nginx /var/log/nginx && \
    touch /var/run/nginx.pid && \
    chown nginx:nginx /var/run/nginx.pid

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD wget --quiet --tries=1 --spider http://localhost:8080/healthz || exit 1

CMD ["nginx", "-g", "daemon off;"]
