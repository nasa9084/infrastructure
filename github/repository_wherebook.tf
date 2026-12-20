resource "github_repository" "wherebook" {
  name         = "wherebook"
  description  = "iOS app that records where you have been in the background and lets you look back by map and date"
  homepage_url = "https://wherebook.web-apps.tech/"

  # GitHub Pages on the free plan needs a public repository
  visibility = "public"

  # only allow squash merge
  allow_merge_commit = false
  allow_rebase_merge = false

  archive_on_destroy = true

  has_issues   = true
  has_projects = true
  has_wiki     = true
}

# serves website/ at https://wherebook.web-apps.tech/ (deployed by the repository's pages.yml workflow)
resource "github_repository_pages" "wherebook" {
  repository = github_repository.wherebook.name

  # deployed by GitHub Actions (actions/deploy-pages)
  build_type = "workflow"
  # The custom domain has been dropped by GitHub twice (after creation and after enabling https_enforced);
  # if the site shows "Site not found", a plan here shows the drift and an apply sets it back
  cname = "wherebook.web-apps.tech"

  https_enforced = true
}
