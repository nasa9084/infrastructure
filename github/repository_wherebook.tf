resource "github_repository" "wherebook" {
  name = "wherebook"

  # GitHub Pages on the free plan needs a public repository
  visibility = "public"

  archive_on_destroy = true

  has_issues   = true
  has_projects = true
  has_wiki     = true
}

import {
  id = "wherebook"
  to = github_repository.wherebook
}

# serves website/ at https://wherebook.web-apps.tech/ (deployed by the repository's pages.yml workflow)
resource "github_repository_pages" "wherebook" {
  repository = github_repository.wherebook.name

  # deployed by GitHub Actions (actions/deploy-pages)
  build_type = "workflow"
  cname      = "wherebook.web-apps.tech"

  # https_enforced is turned on in a follow-up once the certificate for the custom domain is issued
  # (setting it before that fails with 404; see #170)
}
