import {
  id = "kanaria"
  to = github_repository.kanaria
}

resource "github_repository" "kanaria" {
  name         = "kanaria"
  description  = "Japanese keyboard for iPhone (flick and QWERTY)"
  homepage_url = "https://kanaria.web-apps.tech/"

  # GitHub Pages and the standard GitHub Actions runners are free for public repositories
  visibility = "public"

  # merged locally with `git merge --no-ff`
  allow_merge_commit = true

  archive_on_destroy = true

  has_issues   = true
  has_projects = true
  has_wiki     = true
}

# serves website/ at https://kanaria.web-apps.tech/ (deployed by the repository's pages.yml workflow)
resource "github_repository_pages" "kanaria" {
  repository = github_repository.kanaria.name

  # deployed by GitHub Actions (actions/deploy-pages)
  build_type = "workflow"
  # GitHub has dropped the custom domain of the Wherebook site after creation and after enabling https_enforced;
  # if the site shows "Site not found", a plan here shows the drift and an apply sets it back
  cname = "kanaria.web-apps.tech"

  https_enforced = true
}
