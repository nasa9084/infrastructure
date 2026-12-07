resource "cloudflare_page_rule" "root" {
  zone_id  = cloudflare_zone.web_apps_tech.id
  priority = 1

  target = "web-apps.tech/*"
  status = "active"
  actions = {
    forwarding_url = {
      status_code = 301
      url         = "https://blog.web-apps.tech/$1"
    }
  }
}

resource "cloudflare_page_rule" "www" {
  zone_id  = cloudflare_zone.web_apps_tech.id
  priority = 2

  target = "www.web-apps.tech/*"
  status = "active"
  actions = {
    forwarding_url = {
      status_code = 301
      url         = "https://blog.web-apps.tech/$1"
    }
  }
}

// hondana's MCP endpoint is called by a family member's AI agent (Meta's
// Muse), whose client sends "Python-urllib/…" as its User-Agent; Browser
// Integrity Check blocks that with a 403. The app requires a per-member
// bearer token on this path. (A page rule rather than a configuration rule:
// the Terraform token can already manage page rules.)
resource "cloudflare_page_rule" "hondana_mcp" {
  zone_id  = cloudflare_zone.web_apps_tech.id
  priority = 3

  target = "hondana.web-apps.tech/mcp"
  status = "active"
  actions = {
    browser_check = "off"
  }
}
