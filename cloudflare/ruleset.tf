// Configuration rules for the zone (http_config_settings phase).
resource "cloudflare_ruleset" "config_settings" {
  zone_id = cloudflare_zone.web_apps_tech.id
  name    = "Configuration rules"
  kind    = "zone"
  phase   = "http_config_settings"

  rules = [
    {
      // hondana's MCP endpoint is called by a family member's AI agent
      // (Meta's Muse), whose client sends "Python-urllib/…" as its
      // User-Agent; Browser Integrity Check blocks that with a 403. The app
      // requires a per-member bearer token on this path.
      ref         = "hondana_mcp_no_bic"
      description = "hondana /mcp: no Browser Integrity Check"
      expression  = "(http.host eq \"hondana.web-apps.tech\" and http.request.uri.path eq \"/mcp\")"
      action      = "set_config"
      action_parameters = {
        bic = false
      }
    },
  ]
}
