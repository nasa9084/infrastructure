resource "cloudflare_zero_trust_tunnel_cloudflared" "homeassistant" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name       = "homeassistant"
  config_src = "local"
}

resource "cloudflare_zero_trust_tunnel_cloudflared" "proxmox" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name       = "proxmox"
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "proxmox" {
  account_id = cloudflare_zone.web_apps_tech.account.id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.proxmox.id

  source = "cloudflare"
  config = {
    ingress = [
      {
        service  = "https://192.168.1.2:8006"
        hostname = "proxmox.web-apps.tech"

        origin_request = {
          no_tls_verify = true
        }
      },
      {
        service = "http_status:404"
      },
    ]
  }
}

// Tunnel for the home k0s cluster. The connector runs as a Deployment in
// kubernetes/stacks/cloudflared/cloudflared.yaml. Created in the dashboard and
// imported here so that new MCP servers can be added by Terraform.
resource "cloudflare_zero_trust_tunnel_cloudflared" "k8s" {
  account_id = cloudflare_zone.web_apps_tech.account.id

  name       = "k8s"
  config_src = "cloudflare"
}

resource "cloudflare_zero_trust_tunnel_cloudflared_config" "k8s" {
  account_id = cloudflare_zone.web_apps_tech.account.id
  tunnel_id  = cloudflare_zero_trust_tunnel_cloudflared.k8s.id

  source = "cloudflare"
  config = {
    ingress = [
      {
        service  = "http://proxmox-mcp.mcp-proxmox.svc:8000"
        hostname = "mcp-proxmox.web-apps.tech"

        origin_request = {
          http_host_header = "proxmox-mcp.mcp-proxmox.svc:8000"

          // cloudflared rejects requests without a valid Access JWT for this
          // application, so the origin stays closed even if the Access app is
          // misconfigured.
          access = {
            required  = true
            team_name = "nasa9084"
            aud_tag   = [cloudflare_zero_trust_access_application.mcp_proxmox.aud]
          }
        }
      },
      {
        service  = "http://line-bot-mcp.mcp-line-bot.svc.cluster.local:8000"
        hostname = "mcp-line-bot.web-apps.tech"

        origin_request = {
          access = {
            required  = true
            team_name = "nasa9084"
            aud_tag   = [cloudflare_zero_trust_access_application.mcp_line_bot.aud]
          }
        }
      },
      {
        service  = "http://grocy-mcp.mcp-grocy.svc:8000"
        hostname = "mcp-grocy.web-apps.tech"

        origin_request = {
          http_host_header = "grocy-mcp.mcp-grocy.svc:8000"

          access = {
            required  = true
            team_name = "nasa9084"
            aud_tag   = [cloudflare_zero_trust_access_application.mcp_grocy.aud]
          }
        }
      },
      {
        // Wherebook location history (kubernetes/stacks/mcp-wherebook)
        service  = "http://wherebook-mcp.mcp-wherebook.svc:8080"
        hostname = "mcp-wherebook.web-apps.tech"

        origin_request = {
          access = {
            required  = true
            team_name = "nasa9084"
            aud_tag   = [cloudflare_zero_trust_access_application.mcp_wherebook.aud]
          }
        }
      },
      {
        // hondana's MCP endpoint bypasses Access (access.tf), so its
        // requests carry no Access token; the app checks a per-member
        // bearer token instead. Exactly /mcp: every other path falls
        // through to the rule below and still needs Access.
        service  = "http://kkids-sync-web.kkids-sync.svc:8080"
        hostname = "hondana.web-apps.tech"
        path     = "^/mcp$"
      },
      {
        service  = "http://kkids-sync-web.kkids-sync.svc:8080"
        hostname = "hondana.web-apps.tech"

        // No http_host_header: the app compares the Origin of form posts with
        // the Host header, which must stay hondana.web-apps.tech.
        origin_request = {
          access = {
            required  = true
            team_name = "nasa9084"
            aud_tag   = [cloudflare_zero_trust_access_application.hondana.aud]
          }
        }
      },
      {
        service = "http_status:404"
      },
    ]
  }
}
