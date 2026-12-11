resource "github_repository" "gaugeboard" {
  name        = "gaugeboard"
  description = "iOS widgets that show PromQL query results on the Home Screen and Lock Screen"

  # Paid app, so the source stays private. GitHub Actions minutes on private repositories count
  # against the plan's quota (macOS runners at a higher rate), so builds run only on main and by hand
  visibility = "private"

  # merged locally with `git merge --no-ff`
  allow_merge_commit = true

  archive_on_destroy = true

  has_issues = true
}
