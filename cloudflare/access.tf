// //////////////////////////////
// Login methods
// //////////////////////////////

// Google login for people (the portal, used from the claude.ai connectors).
// OAuth client: Google Cloud console > APIs & Services > Credentials,
// redirect URI https://nasa9084.cloudflareaccess.com/cdn-cgi/access/callback
resource "cloudflare_zero_trust_access_identity_provider" "google" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name = "Google"
  type = "google"
  config = {
    client_id     = var.google_oauth_client_id
    client_secret = var.google_oauth_client_secret
  }
}

// //////////////////////////////
// Reusable policies
// //////////////////////////////

resource "cloudflare_zero_trust_access_policy" "email" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name     = "Email"
  decision = "allow"
  include = [
    for e in var.access_allowed_emails : { email = { email = e } }
  ]
}

// //////////////////////////////
// MCP upstream servers
// //////////////////////////////

// The MCP server portal sends this token to every upstream server
// (auth_type = "bearer" with custom headers in mcp_portal.tf).
// The secret is stored in the Terraform Cloud state.
resource "cloudflare_zero_trust_access_service_token" "mcp_portal" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name     = "mcp-portal-upstream"
  duration = "8760h"
}

resource "cloudflare_zero_trust_access_policy" "mcp_portal_upstream" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name     = "mcp-portal-upstream"
  decision = "non_identity"
  include = [
    { service_token = { token_id = cloudflare_zero_trust_access_service_token.mcp_portal.id } },
  ]
}

resource "cloudflare_zero_trust_access_application" "mcp_proxmox" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name             = "mcp-proxmox"
  type             = "self_hosted"
  domain           = "mcp-proxmox.web-apps.tech"
  session_duration = "24h"

  destinations = [
    { type = "public", uri = "mcp-proxmox.web-apps.tech" },
  ]

  // Reached only through the portal, like the other MCP servers.
  policies = [
    { id = cloudflare_zero_trust_access_policy.mcp_portal_upstream.id, precedence = 1 },
  ]
}

// Reached only through the portal (the "LINE Bot" claude.ai connector with a fixed bearer
// is retired), so only the portal's service token is allowed.
resource "cloudflare_zero_trust_access_application" "mcp_line_bot" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name             = "mcp-line-bot"
  type             = "self_hosted"
  domain           = "mcp-line-bot.web-apps.tech"
  session_duration = "24h"

  destinations = [
    { type = "public", uri = "mcp-line-bot.web-apps.tech" },
  ]

  policies = [
    { id = cloudflare_zero_trust_access_policy.mcp_portal_upstream.id, precedence = 1 },
  ]
}

// Reached only through the portal; Claude Code can use the portal too (OAuth
// on localhost is allowed), so there is no separate service token.
resource "cloudflare_zero_trust_access_application" "mcp_grocy" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name             = "mcp-grocy"
  type             = "self_hosted"
  domain           = "mcp-grocy.web-apps.tech"
  session_duration = "24h"

  destinations = [
    { type = "public", uri = "mcp-grocy.web-apps.tech" },
  ]

  policies = [
    { id = cloudflare_zero_trust_access_policy.mcp_portal_upstream.id, precedence = 1 },
  ]
}

// Wherebook's location history (kubernetes/stacks/mcp-wherebook). Reached only
// through the portal.
resource "cloudflare_zero_trust_access_application" "mcp_wherebook" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name             = "mcp-wherebook"
  type             = "self_hosted"
  domain           = "mcp-wherebook.web-apps.tech"
  session_duration = "24h"

  destinations = [
    { type = "public", uri = "mcp-wherebook.web-apps.tech" },
  ]

  policies = [
    { id = cloudflare_zero_trust_access_policy.mcp_portal_upstream.id, precedence = 1 },
  ]
}

// //////////////////////////////
// ほんだな (kkids-sync)
// //////////////////////////////

// Family members and the owner sign in with an email one-time PIN; the owner
// can use Google as well. The app itself decides who may see the admin pages.
resource "cloudflare_zero_trust_access_policy" "hondana" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name     = "hondana"
  decision = "allow"
  include = [
    for e in var.hondana_allowed_emails : { email = { email = e } }
  ]
}

resource "cloudflare_zero_trust_access_application" "hondana" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name             = "hondana"
  type             = "self_hosted"
  domain           = "hondana.web-apps.tech"
  session_duration = "720h" // family members should not have to sign in often

  destinations = [
    { type = "public", uri = "hondana.web-apps.tech" },
  ]

  allowed_idps = [
    cloudflare_zero_trust_access_identity_provider.onetimepin.id,
    cloudflare_zero_trust_access_identity_provider.google.id,
  ]

  policies = [
    { id = cloudflare_zero_trust_access_policy.hondana.id, precedence = 1 },
  ]
}

// hondana's MCP endpoint is for a family member's own AI agent (Meta's
// Muse), which runs in someone else's cloud and cannot sign in to Access.
// The app checks a per-member bearer token on every request instead; this
// more specific path takes precedence over the hondana application above.
resource "cloudflare_zero_trust_access_policy" "hondana_mcp_bypass" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name     = "hondana-mcp-bypass"
  decision = "bypass"
  include = [
    { everyone = {} },
  ]
}

resource "cloudflare_zero_trust_access_application" "hondana_mcp" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name = "hondana-mcp"
  type = "self_hosted"

  destinations = [
    { type = "public", uri = "hondana.web-apps.tech/mcp" },
  ]

  policies = [
    { id = cloudflare_zero_trust_access_policy.hondana_mcp_bypass.id, precedence = 1 },
  ]
}

// One-time PIN login method. Enabled by default when Zero Trust was set up;
// the portal only allows Google (allowed_idps in mcp_portal.tf).
resource "cloudflare_zero_trust_access_identity_provider" "onetimepin" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name   = ""
  type   = "onetimepin"
  config = {}
}
