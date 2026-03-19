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
            IC[nginx-ingress<br/>controller<br/>shared, cluster-wide]
        end
        subgraph docs-ns["riai-docs namespace"]
            Svc[docs Service<br/>ClusterIP :80]
            Pod[docs Pod<br/>nginx :80<br/>static MkDocs site]
        end
    end

    subgraph Keycloak
        KC[Keycloak<br/>riai-sec realm]
    end

    Browser -->|1. GET /riai/docs/| R53
    R53 --> ALB
    ALB --> IC
    IC -->|2. rewrite /riai/docs/* → /*| Svc
    Svc --> Pod
    Pod -->|3. HTML + JS| Browser
    Browser <-->|4-6. OIDC flow| KC
```

```mermaid
sequenceDiagram
    participant B as Browser
    participant ALB as ALB
    participant IC as nginx-ingress controller
    participant N as docs Pod (nginx)
    participant KC as Keycloak

    B->>ALB: GET /riai/docs/
    ALB->>IC: forward
    IC->>N: GET / (path rewritten)
    N->>B: HTML + keycloak-auth.js
    Note over B: JS checks sessionStorage<br/>No valid token found

    B->>KC: Authorization request (PKCE S256)
    Note over KC: User authenticates<br/>(or SSO session)
    KC->>B: Redirect to /riai/docs/callback/?code=...&state=...

    B->>ALB: GET /riai/docs/callback/?code=...
    ALB->>IC: forward
    IC->>N: GET /callback/ (path rewritten)
    N->>B: callback HTML + JS
    Note over B: JS validates state

    B->>KC: POST /token (code + code_verifier)
    KC->>B: access_token, id_token

    Note over B: Tokens stored in sessionStorage<br/>Redirect to original page

    B->>ALB: GET /riai/docs/
    ALB->>IC: forward
    IC->>N: GET /
    N->>B: HTML + JS
    Note over B: JS finds valid token<br/>Page renders normally
```

All auth happens client-side in the browser. The nginx pod serves static files
only — it has no awareness of Keycloak. The JS auth wrapper (`keycloak-auth.js`)
loaded on every page handles the OIDC flow.

## User Journey

### 1. User navigates to the docs URL

```
Browser → https://dev01.riai.example.com/riai/docs/
```

### 2. DNS + ALB routing

Route 53 resolves `dev01.riai.example.com` to the ALB. The ALB forwards all
traffic to the nginx-ingress controller running in EKS.

### 3. Ingress path rewrite

The nginx-ingress controller matches the path against two Ingress resources:

- `/riai/docs` (exact) → 301 redirect to `/riai/docs/` (trailing slash)
- `/riai/docs/(.*)` → rewrite to `/$1`, forward to the `docs` ClusterIP
  Service on port 80

So `/riai/docs/` becomes `/` when it hits the docs nginx pod.
`/riai/docs/some/page/` becomes `/some/page/`.

### 4. nginx pod serves the HTML page

The docs nginx pod serves the MkDocs-built static site from
`/usr/share/nginx/html/`. HTML responses have `Cache-Control: no-cache` so the
browser always fetches fresh HTML (and therefore always runs the auth JS).

The HTML page loads two scripts (via MkDocs `extra_javascript`):

1. `keycloak-config.js` — sets `window.__KEYCLOAK_CONFIG__` with the Keycloak
   URL, realm, client ID, and base path (injected from SSM at build time)
2. `keycloak-auth.js` — the auth wrapper IIFE that runs immediately

### 5. Auth wrapper checks for a valid token

`keycloak-auth.js` runs on every page load and checks `sessionStorage` for an
existing access token with a valid expiry (30-second buffer before actual
expiry).

**If a valid token exists** → the page renders normally. Done.

**If no valid token** → the wrapper redirects to Keycloak (step 6).

### 6. Redirect to Keycloak login

The wrapper builds an OIDC Authorization Code + PKCE request:

```
https://<keycloak-url>/realms/riai-sec/protocol/openid-connect/auth
  ?response_type=code
  &client_id=docs-web-core
  &redirect_uri=https://dev01.riai.example.com/riai/docs/callback/
  &scope=openid profile email
  &state=<random>
  &code_challenge=<S256 hash of verifier>
  &code_challenge_method=S256
```

Before redirecting, it saves to `sessionStorage`:
- `state` (for CSRF validation on return)
- `code_verifier` (for PKCE token exchange)
- `return_url` (the page the user was trying to access)

The browser navigates to Keycloak. If the user is not already authenticated
with Keycloak (no SSO session), they see the Keycloak login page (which
federates to Entra ID via the configured identity provider). If they have an
active SSO session, Keycloak immediately redirects back.

### 7. Keycloak authenticates and redirects back

After successful authentication, Keycloak redirects to:

```
https://dev01.riai.example.com/riai/docs/callback/?code=<authz_code>&state=<state>
```

### 8. Callback page loads

The request hits the same path: ALB → nginx-ingress → docs pod. The ingress
rewrites `/riai/docs/callback/` to `/callback/`. nginx serves
`/callback/index.html` — a minimal MkDocs page that shows "Authenticating…"
and loads the same two JS files.

### 9. Auth wrapper handles the callback

`keycloak-auth.js` detects the current path is `/riai/docs/callback/` and
enters callback mode:

1. Extracts `code` and `state` from the query string
2. Validates `state` matches the value saved in `sessionStorage`
3. If state mismatch → clears tokens, restarts login
4. If valid → exchanges the authorization code for tokens

### 10. Token exchange (browser → Keycloak)

The wrapper POSTs directly to the Keycloak token endpoint:

```
POST /realms/riai-sec/protocol/openid-connect/token

grant_type=authorization_code
client_id=docs-web-core
code=<authz_code>
redirect_uri=https://dev01.riai.example.com/riai/docs/callback/
code_verifier=<original verifier>
```

This is a public client (no client secret) — PKCE S256 is the proof mechanism.
Keycloak validates the code + verifier and returns:

```json
{
  "access_token": "...",
  "id_token": "...",
  "refresh_token": "...",
  "expires_in": 300
}
```

### 11. Tokens stored, user redirected to original page

The wrapper stores the tokens and computed expiry in `sessionStorage`, then
redirects the browser to the `return_url` saved in step 6.

```
Browser → https://dev01.riai.example.com/riai/docs/  (or whatever page they wanted)
```

### 12. Page loads with valid token

The auth wrapper runs again, finds a valid token in `sessionStorage`, and does
nothing. The MkDocs page renders normally. The user sees the docs.

### 13. Subsequent navigation

MkDocs Material uses client-side navigation (XHR/fetch for page content). The
auth JS only runs on full page loads. As long as the token hasn't expired, the
user browses freely. If they do a hard refresh after token expiry, the wrapper
silently re-authenticates (Keycloak SSO session is usually still active, so
it's a transparent redirect round-trip).

## Session lifecycle

| Event | Behavior |
|---|---|
| First visit | Redirect to Keycloak → login → callback → token stored |
| Page navigation | Token checked, valid → page renders |
| Token expired + refresh | Wrapper redirects to Keycloak, SSO session auto-authenticates |
| Browser tab closed | `sessionStorage` cleared, next visit requires re-auth |
| Keycloak session expired | Full login required on next visit |

## Security notes

- **No client secret** — `docs-web-core` is a public OIDC client. PKCE S256
  is the only proof mechanism, which is the correct pattern for browser-based
  SPAs/static sites.
- **sessionStorage** — tokens are scoped to the browser tab and cleared on
  close. Not persisted across sessions.
- **No server-side token validation** — the nginx pod serves static files
  only. Auth is purely client-side. This means a determined user could bypass
  the JS check, but the docs content is internal documentation, not sensitive
  data. For path-level authorization (future), server-side `auth_request` will
  be added.

## Future: group-based path authorization

The nginx pod architecture was chosen to support server-side access control.
When needed, nginx `location` blocks with `auth_request` can enforce per-path
restrictions based on Keycloak group membership (e.g., `/engineering/` only for
the `engineering` group). This is not possible with a pure S3 + CloudFront
setup.
