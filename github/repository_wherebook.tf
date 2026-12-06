# The nasa9084/wherebook repository itself is not managed here; only its GitHub Pages site,
# which serves website/ at https://wherebook.web-apps.tech/ (deployed by the repository's pages.yml workflow)
resource "github_repository_pages" "wherebook" {
  repository = "wherebook"

  # deployed by GitHub Actions (actions/deploy-pages)
  build_type = "workflow"
  cname      = "wherebook.web-apps.tech"

  # https_enforced is turned on in a follow-up once the certificate for the custom domain is issued
  # (setting it before that fails with 404; see #170)
}
