# Renamed from letterpush (the app became Typepush before its first release)
moved {
  from = github_repository.letterpush
  to   = github_repository.typepush
}

moved {
  from = github_repository_pages.letterpush
  to   = github_repository_pages.typepush
}

resource "github_repository" "typepush" {
  name         = "typepush"
  description  = "iOS editor for Hugo blogs: write posts in Markdown, add photos, and commit and push to the blog's git repository"
  homepage_url = "https://typepush.web-apps.tech/"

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

# serves website/ at https://typepush.web-apps.tech/ (deployed by the repository's pages.yml workflow)
resource "github_repository_pages" "typepush" {
  repository = github_repository.typepush.name

  # deployed by GitHub Actions (actions/deploy-pages)
  build_type = "workflow"
  # GitHub has dropped the custom domain when a Pages site is created (Kanaria and Wherebook);
  # if the site shows "Site not found" or a certificate error, a plan here shows the drift and an apply sets it back
  cname = "typepush.web-apps.tech"

  # left off to match Kanaria and Wherebook
  https_enforced = false
}
