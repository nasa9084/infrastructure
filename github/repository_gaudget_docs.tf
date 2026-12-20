import {
  id = "gaudget-docs"
  to = github_repository.gaudget_docs
}

resource "github_repository" "gaudget_docs" {
  name         = "gaudget-docs"
  description  = "How-to page for Gaudget (iOS PromQL widgets)"
  homepage_url = "https://gaudget.web-apps.tech/"

  # GitHub Pages on the free plan needs a public repository
  # (created private, so the first apply makes it public)
  visibility = "public"

  # only allow squash merge
  allow_merge_commit = false
  allow_rebase_merge = false

  archive_on_destroy     = true
  delete_branch_on_merge = true

  has_issues = true
}

# serves the repository root at https://gaudget.web-apps.tech/
resource "github_repository_pages" "gaudget_docs" {
  repository = github_repository.gaudget_docs.name

  # plain HTML, no build step
  build_type = "legacy"
  # GitHub has dropped the custom domain right after creating a Pages site (Wherebook, Kanaria);
  # if the site shows "Site not found", a plan here shows the drift and an apply sets it back
  cname = "gaudget.web-apps.tech"

  source {
    branch = "main"
    path   = "/"
  }

  https_enforced = true
}
