/**
 * Keycloak OIDC Authorization Code + PKCE auth wrapper for MkDocs.
 *
 * Runs on every page load. If no valid token is found in sessionStorage,
 * redirects the user to Keycloak login. On return from Keycloak, exchanges
 * the authorization code for tokens and stores them for the session.
 *
 * Configuration is injected at build time via window.__KEYCLOAK_CONFIG__
 * or falls back to defaults suitable for dev01.
 */
(function () {
  "use strict";

  // ---------------------------------------------------------------------------
  // Config
  // ---------------------------------------------------------------------------
  const CONFIG = Object.assign(
    {
      clientId: "docs-web-core",
      realm: "riai-sec",
      keycloakUrl: "",
      basePath: "/riai/docs",
    },
    window.__KEYCLOAK_CONFIG__ || {}
  );

  const STORAGE_PREFIX = "riai_docs_";
  const TOKEN_KEY = STORAGE_PREFIX + "access_token";
  const ID_TOKEN_KEY = STORAGE_PREFIX + "id_token";
  const REFRESH_TOKEN_KEY = STORAGE_PREFIX + "refresh_token";
  const EXPIRY_KEY = STORAGE_PREFIX + "token_expiry";
  const STATE_KEY = STORAGE_PREFIX + "oidc_state";
  const VERIFIER_KEY = STORAGE_PREFIX + "oidc_code_verifier";
  const RETURN_URL_KEY = STORAGE_PREFIX + "return_url";

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------
  function oidcEndpoint(path) {
    return (
      CONFIG.keycloakUrl +
      "/realms/" +
      CONFIG.realm +
      "/protocol/openid-connect/" +
      path
    );
  }

  function generateRandom(length) {
    var bytes = new Uint8Array(length);
    crypto.getRandomValues(bytes);
    return Array.from(bytes, function (b) {
      return b.toString(16).padStart(2, "0");
    }).join("");
  }

  function base64UrlEncode(buffer) {
    return btoa(String.fromCharCode.apply(null, new Uint8Array(buffer)))
      .replace(/\+/g, "-")
      .replace(/\//g, "_")
      .replace(/=+$/g, "");
  }

  function sha256(plain) {
    var data = new TextEncoder().encode(plain);
    return crypto.subtle.digest("SHA-256", data);
  }

  function isTokenValid() {
    var expiry = sessionStorage.getItem(EXPIRY_KEY);
    if (!expiry) return false;
    // 30-second buffer before actual expiry
    return Date.now() < Number(expiry) - 30000;
  }

  function currentPageUrl() {
    return window.location.href.split("?")[0].split("#")[0];
  }

  // ---------------------------------------------------------------------------
  // PKCE Auth Flow
  // ---------------------------------------------------------------------------
  async function redirectToLogin() {
    var state = generateRandom(32);
    var codeVerifier = generateRandom(64);
    var hashed = await sha256(codeVerifier);
    var codeChallenge = base64UrlEncode(hashed);

    sessionStorage.setItem(STATE_KEY, state);
    sessionStorage.setItem(VERIFIER_KEY, codeVerifier);
    sessionStorage.setItem(RETURN_URL_KEY, currentPageUrl());

    var redirectUri = window.location.origin + CONFIG.basePath + "/callback/";

    var params = new URLSearchParams({
      response_type: "code",
      client_id: CONFIG.clientId,
      redirect_uri: redirectUri,
      scope: "openid profile email",
      state: state,
      code_challenge: codeChallenge,
      code_challenge_method: "S256",
    });

    window.location.assign(oidcEndpoint("auth") + "?" + params.toString());
  }

  async function exchangeCode(code) {
    var redirectUri = window.location.origin + CONFIG.basePath + "/callback/";
    var codeVerifier = sessionStorage.getItem(VERIFIER_KEY);

    var body = new URLSearchParams({
      grant_type: "authorization_code",
      client_id: CONFIG.clientId,
      code: code,
      redirect_uri: redirectUri,
      code_verifier: codeVerifier,
    });

    var response = await fetch(oidcEndpoint("token"), {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: body,
    });

    if (!response.ok) {
      throw new Error("Token exchange failed: " + response.status);
    }

    return response.json();
  }

  function storeTokens(tokenResponse) {
    sessionStorage.setItem(TOKEN_KEY, tokenResponse.access_token);
    if (tokenResponse.id_token) {
      sessionStorage.setItem(ID_TOKEN_KEY, tokenResponse.id_token);
    }
    if (tokenResponse.refresh_token) {
      sessionStorage.setItem(REFRESH_TOKEN_KEY, tokenResponse.refresh_token);
    }
    // expires_in is in seconds
    var expiresAt = Date.now() + tokenResponse.expires_in * 1000;
    sessionStorage.setItem(EXPIRY_KEY, String(expiresAt));
  }

  function clearTokens() {
    sessionStorage.removeItem(TOKEN_KEY);
    sessionStorage.removeItem(ID_TOKEN_KEY);
    sessionStorage.removeItem(REFRESH_TOKEN_KEY);
    sessionStorage.removeItem(EXPIRY_KEY);
    sessionStorage.removeItem(STATE_KEY);
    sessionStorage.removeItem(VERIFIER_KEY);
  }

  // ---------------------------------------------------------------------------
  // Callback handler
  // ---------------------------------------------------------------------------
  async function handleCallback() {
    var params = new URLSearchParams(window.location.search);
    var code = params.get("code");
    var returnedState = params.get("state");
    var savedState = sessionStorage.getItem(STATE_KEY);

    if (!code || !returnedState || returnedState !== savedState) {
      clearTokens();
      redirectToLogin();
      return;
    }

    try {
      var tokenResponse = await exchangeCode(code);
      storeTokens(tokenResponse);

      var returnUrl = sessionStorage.getItem(RETURN_URL_KEY) || CONFIG.basePath + "/";
      sessionStorage.removeItem(RETURN_URL_KEY);
      window.location.replace(returnUrl);
    } catch (err) {
      console.error("[keycloak-auth] Token exchange error:", err);
      clearTokens();
      redirectToLogin();
    }
  }

  // ---------------------------------------------------------------------------
  // Entry point — runs on every page load
  // ---------------------------------------------------------------------------
  var path = window.location.pathname;
  var isCallback =
    path === CONFIG.basePath + "/callback/" ||
    path === CONFIG.basePath + "/callback";

  if (isCallback) {
    handleCallback();
  } else if (!isTokenValid()) {
    redirectToLogin();
  }
  // else: token is valid, page loads normally
})();
