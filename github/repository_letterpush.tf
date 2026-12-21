import {
  id = "letterpush"
  to = github_repository.letterpush
}

resource "github_repository" "letterpush" {
  name         = "letterpush"
  description  = "iOS editor for Hugo blogs: write posts in Markdown, add photos, and commit and push to the blog's git repository"
  homepage_url = "https://letterpush.web-apps.tech/"

  # GitHub Pages and the standard GitHub Actions runners are free for public repositories
  visibility = "public"

  # only allow squash merge
  allow_merge_commit = false
  allow_rebase_merge = false

  archive_on_destroy     = true
  delete_branch_on_merge = true

  has_issues   = true
  has_projects = true
  has_wiki     = true
}

# serves website/ at https://letterpush.web-apps.tech/ (deployed by the repository's pages.yml workflow)
resource "github_repository_pages" "letterpush" {
  repository = github_repository.letterpush.name

  # deployed by GitHub Actions (actions/deploy-pages)
  build_type = "workflow"
  # GitHub has dropped the custom domain when a Pages site is created (Kanaria and Wherebook);
  # if the site shows "Site not found" or a certificate error, a plan here shows the drift and an apply sets it back
  cname = "letterpush.web-apps.tech"

  # left off to match Kanaria and Wherebook
  https_enforced = false
}
