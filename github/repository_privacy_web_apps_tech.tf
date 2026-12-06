resource "github_repository" "privacy_web_apps_tech" {
  name         = "privacy.web-apps.tech"
  description  = "Privacy policy for nasa9084's iOS apps (Kanaria, Wherebook)"
  homepage_url = "https://privacy.web-apps.tech/"

  # GitHub Pages on the free plan needs a public repository
  visibility = "public"

  # only allow squash merge
  allow_merge_commit = false
  allow_rebase_merge = false

  archive_on_destroy     = true
  delete_branch_on_merge = true

  has_issues = true
}

import {
  id = "privacy.web-apps.tech"
  to = github_repository_pages.privacy_web_apps_tech
}

resource "github_repository_pages" "privacy_web_apps_tech" {
  repository = github_repository.privacy_web_apps_tech.name

  # plain HTML, no build step
  build_type = "legacy"
  cname      = "privacy.web-apps.tech"

  source {
    branch = "main"
    path   = "/"
  }

  https_enforced = true
}
