# Docs Site Authentication Flow

End-to-end user journey for accessing the RIAI docs site at
`https://<env>.riai.example.com/riai/docs/`.

## Architecture

```mermaid
flowchart LR
    subgraph Internet
        Browser[Browser]
    end

    subgraph AWS
        R53[Route 53]
        ALB[ALB]
    end

    subgraph EKS["EKS Cluster"]
        subgraph ingress-ns["ingress-nginx namespace"]
            IC[nginx-ingress<br/>controller]
        end
        subgraph docs-ns["riai-docs namespace"]
            Svc[docs Service<br/>ClusterIP :80 → :4180]
            subgraph Pod["docs Pod"]
                OAP[oauth2-proxy :4180<br/>OIDC auth + reverse proxy]
                Nginx[nginx :80<br/>static MkDocs site]
            end
        end
    end

    subgraph Keycloak
        KC[Keycloak<br/>riai-sec realm]
    end

    Browser -->|1. GET /riai/docs/| R53
    R53 --> ALB
    ALB --> IC
    IC -->|rewrite path| Svc
    Svc --> OAP
    OAP -->|2. check session| OAP
    OAP -.->|3. no session: redirect| KC
    KC -.->|4. callback + code| OAP
    OAP -->|5. authenticated| Nginx
    Nginx -->|6. serve content| OAP
    OAP -->|7. response| Browser
```

```mermaid
sequenceDiagram
    participant B as Browser
    participant IC as nginx-ingress
    participant O as oauth2-proxy
    participant N as nginx
    participant KC as Keycloak

    B->>IC: GET /riai/docs/
    IC->>O: GET / (path rewritten)
    O-->>O: check session cookie
    Note over O: No valid session

    O->>B: redirect to Keycloak /auth (PKCE S256)
    B->>KC: Authorization request
    Note over KC: User authenticates<br/>(Entra ID federation)
    KC->>B: redirect to /riai/docs/oauth2/callback?code=...

    B->>IC: GET /riai/docs/oauth2/callback?code=...
    IC->>O: GET /oauth2/callback?code=...
    O->>KC: POST /token (code + code_verifier)
    KC->>O: access_token, id_token
    O->>B: Set encrypted session cookie + redirect to /riai/docs/

    B->>IC: GET /riai/docs/ (with session cookie)
    IC->>O: GET /
    O-->>O: validate session cookie
    O->>N: GET / (proxied upstream)
    N->>O: HTML content
    O->>B: HTML content
```

Auth is enforced server-side by nginx + oauth2-proxy. nginx will not serve any
content until oauth2-proxy confirms the user has a valid session. Disabling
JavaScript in the browser does not bypass authentication.

## How it works

### Server-side enforcement

Every request to the docs site goes through oauth2-proxy first. oauth2-proxy
is the entry point — the K8s Service routes traffic to oauth2-proxy (port
4180), which checks for a valid encrypted session cookie:

- Valid cookie → proxies the request to nginx (localhost:80) → content served
- No cookie or expired → redirects the browser to Keycloak login

nginx is a pure static file server with no auth logic. It only receives
requests that oauth2-proxy has already authenticated.

### OIDC flow (handled by oauth2-proxy)

oauth2-proxy implements the full Authorization Code + PKCE flow:

1. Redirects the browser to Keycloak with a PKCE challenge
2. Keycloak authenticates the user (via Entra ID federation)
3. Keycloak redirects back to `/riai/docs/oauth2/callback` with an auth code
4. oauth2-proxy exchanges the code for tokens (server-to-server)
5. Creates an encrypted session cookie and sets it on the browser
6. Redirects the browser to the original page

### What is excluded from auth

- `/healthz` — K8s health probe endpoint (no auth)
- `/oauth2/*` — oauth2-proxy endpoints (login, callback, sign_out)

Everything else requires authentication.

## Session lifecycle

| Event | Behavior |
|---|---|
| First visit | Redirect to Keycloak → login → callback → session cookie set |
| Page navigation | Session cookie sent → oauth2-proxy validates → content served |
| Session expired | oauth2-proxy returns 401 → redirect to Keycloak (SSO may auto-login) |
| Browser closed | Cookie persists until expiry (configurable) |
| Explicit logout | Hit `/oauth2/sign_out` to clear session |

## Security notes

- Auth is server-side — nginx refuses to serve content without a valid session
- Session cookie is encrypted with a server-side secret (not readable by the browser)
- PKCE S256 is used for the OIDC flow (public client, no client secret needed)
- oauth2-proxy validates sessions locally using the encrypted cookie
- Disabling JavaScript does not bypass authentication

## Future: group-based path authorization

oauth2-proxy can forward user claims as HTTP headers (e.g.,
`X-Auth-Request-Groups`). nginx can use these headers with `map` or `if`
directives to enforce per-path access based on Keycloak group membership.
