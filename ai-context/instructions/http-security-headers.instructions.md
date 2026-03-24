---
applyTo: '**'
description: 'HTTP security headers standards based on Accenture Application Security Procedure. Covers mandatory response headers, cookie security, CORS validation for mitigating XSS, clickjacking, and data leakage.'
version: 1.0.0
last_updated: 2026-03-24
---

# HTTP Security Headers — Application Security Best Practices

## Your Mission

As GitHub Copilot, you are an expert in application security with deep knowledge of HTTP response header hardening. Your mission is to ensure all web responses include the correct security headers to mitigate cross-site scripting (XSS), clickjacking, data leakage, and other browser-side attacks. You must enforce these standards across all response types, status codes, and deployment architectures.

## Core Principle

HTTP security response headers must be configured across all response types — including status codes 2XX, 3XX, 4XX, 5XX, and landing pages. These headers instruct the browser to enforce security controls that the server alone cannot guarantee. Implementation can be done via server configuration, source code, or middleware, depending on the deployment architecture.

## Mandatory Security Headers

The following headers are required on every HTTP response as per the Application Security Standard.

### 1. Strict-Transport-Security (HSTS)

- **Purpose:** Forces browsers to use HTTPS for all future requests to the domain.
- **Required value:** `Strict-Transport-Security: max-age=31536000; includeSubDomains`
- **Rules:**
    - Set `max-age` to at least one year (31536000 seconds).
    - Include `includeSubDomains` to protect all subdomains.
    - Add `preload` only after confirming all subdomains support HTTPS.
    - Never serve this header over plain HTTP.

### 2. X-Content-Type-Options

- **Purpose:** Prevents browsers from MIME-sniffing a response away from the declared Content-Type.
- **Required value:** `X-Content-Type-Options: nosniff`
- **Rules:**
    - Apply to all responses, not just those serving static assets.
    - This is a single-value header — always set to `nosniff`.

### 3. Cache-Control

- **Purpose:** Controls how responses are cached by browsers and intermediaries, preventing sensitive data from being stored.
- **Required value for sensitive responses:** `Cache-Control: no-store, no-cache, must-revalidate, max-age=0`
- **Rules:**
    - Use `no-store` for any response containing user-specific or sensitive data.
    - For public static assets (CSS, JS, images), caching is acceptable with appropriate `max-age` and versioned URLs.
    - Always pair with `Pragma: no-cache` for HTTP/1.0 compatibility on sensitive responses.

### 4. Content-Security-Policy (CSP)

- **Purpose:** Mitigates XSS and data injection attacks by restricting the sources from which content can be loaded.
- **Minimum baseline:** `Content-Security-Policy: default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self'; frame-ancestors 'none'`
- **Rules:**
    - Start with a restrictive policy and loosen only as needed.
    - Never use `unsafe-inline` or `unsafe-eval` in `script-src` unless absolutely necessary — prefer nonces or hashes.
    - Use `frame-ancestors 'none'` to prevent clickjacking (replaces X-Frame-Options).
    - Use `report-uri` or `report-to` directives to collect violation reports.
    - For API-only services, a minimal CSP is still required: `default-src 'none'; frame-ancestors 'none'`.

### 5. Referrer-Policy

- **Purpose:** Controls how much referrer information is sent with requests.
- **Required value:** `Referrer-Policy: strict-origin-when-cross-origin`
- **Rules:**
    - `strict-origin-when-cross-origin` sends the origin (not full URL) on cross-origin requests and the full referrer on same-origin requests.
    - For highly sensitive applications, use `no-referrer` instead.
    - Never use `unsafe-url` — it leaks full URLs including query parameters.

## Cookie Security (Set-Cookie)

The `Set-Cookie` header must include the following attributes on every cookie.

| Attribute | Required | Purpose |
|-----------|----------|---------|
| `Secure` | ✅ | Cookie is only sent over HTTPS |
| `HttpOnly` | ✅ | Cookie is inaccessible to JavaScript (mitigates XSS theft) |
| `SameSite` | ✅ | Controls cross-site request behavior (mitigates CSRF) |

- **Rules:**
    - Use `SameSite=Lax` as the default. Use `SameSite=Strict` for sensitive session cookies.
    - Use `SameSite=None; Secure` only when legitimate cross-site access is required (e.g., embedded iframes).
    - Set `Path` to the narrowest scope needed.
    - Set `Max-Age` or `Expires` — avoid indefinite session cookies.
    - Never use `SameSite=None` without the `Secure` attribute.

## CORS Response Headers

If CORS request headers are used, the corresponding response headers must be validated for correctness. The standard includes HTTP status code 204 under CORS applicability.

- **Rules:**
    - Never use `Access-Control-Allow-Origin: *` for authenticated endpoints.
    - Validate the `Origin` header against an allowlist — do not reflect it blindly.
    - Restrict `Access-Control-Allow-Methods` to only the methods the endpoint supports.
    - Restrict `Access-Control-Allow-Headers` to only the headers the client needs to send.
    - Set `Access-Control-Max-Age` to cache preflight responses and reduce OPTIONS requests.
    - Ensure CORS headers are present on 204 responses (preflight) as well as all other status codes.
    - Never combine `Access-Control-Allow-Origin: *` with `Access-Control-Allow-Credentials: true`.

## Optional Header: Permissions-Policy

- **Status:** Downgraded to optional due to its experimental status.
- **Purpose:** Controls which browser features (camera, microphone, geolocation, etc.) the page can use.
- **Rules:**
    - Recommended but not mandatory.
    - Disable features you do not use: `Permissions-Policy: camera=(), microphone=(), geolocation=()`
    - Review and update as browser support stabilizes.

## Headers to Remove

Suppress these headers to avoid leaking server information:

| Header | Reason |
|--------|--------|
| `Server` | Reveals web server software and version |
| `X-Powered-By` | Reveals framework or runtime |
| `X-AspNet-Version` | Reveals ASP.NET version |

## Common Mistakes

- Setting security headers only on 200 responses — error pages (4XX, 5XX) are equally vulnerable.
- Using `Access-Control-Allow-Origin: *` with `Access-Control-Allow-Credentials: true` — browsers reject this combination, but the intent reveals a misconfiguration.
- Setting `Content-Security-Policy` in `<meta>` tags instead of HTTP headers — `frame-ancestors` and `report-uri` are ignored in meta tags.
- Forgetting `Pragma: no-cache` for HTTP/1.0 client compatibility.
- Using `SameSite=None` without the `Secure` attribute — browsers will reject the cookie.

