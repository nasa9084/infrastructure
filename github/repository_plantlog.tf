# created by hand on 2026-09-26, so take it over instead of creating it
import {
  id = "plantlog"
  to = github_repository.plantlog
}

resource "github_repository" "plantlog" {
  name        = "plantlog"
  description = "iOS app for keeping records of your plants (Botaniclip)"

  # the standard GitHub Actions runners are free for public repositories
  visibility = "public"

  # only allow squash merge
  allow_merge_commit = false
  allow_rebase_merge = false

  archive_on_destroy     = true
  delete_branch_on_merge = true

  has_issues   = true
  has_projects = true
  has_wiki     = false
}
