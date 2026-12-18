# created by hand on 2026-12-12 while HCP Terraform was down, so take it over instead of creating it
import {
  id = "gaudget"
  to = github_repository.gaudget
}

resource "github_repository" "gaudget" {
  name        = "gaudget"
  description = "iOS widgets that show PromQL query results on the Home Screen and Lock Screen"

  # Paid app, so the source stays private. GitHub Actions minutes on private repositories count
  # against the plan's quota (macOS runners at a higher rate), so the app builds on Xcode Cloud instead
  visibility = "private"

  # only allow squash merge (as the repository was set up)
  allow_merge_commit = false
  allow_rebase_merge = false

  archive_on_destroy     = true
  delete_branch_on_merge = true

  has_issues = true
}
