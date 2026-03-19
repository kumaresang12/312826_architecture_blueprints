/**
 * Keycloak configuration for the docs auth wrapper.
 *
 * In the GitHub Actions pipeline, this file is generated dynamically from
 * SSM parameters (/${env}/riai/docs/keycloak/*). For local development,
 * these defaults are used as-is.
 */
window.__KEYCLOAK_CONFIG__ = {
  clientId: "docs-web-core",
  realm: "riai-sec",
  keycloakUrl: "https://dev01.riai.example.com/keycloak",
  basePath: "/riai/docs",
};
