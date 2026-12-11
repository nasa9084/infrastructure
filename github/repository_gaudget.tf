resource "github_repository" "gaudget" {
  name        = "gaudget"
  description = "iOS widgets that show PromQL query results on the Home Screen and Lock Screen"

  # Paid app, so the source stays private. GitHub Actions minutes on private repositories count
  # against the plan's quota (macOS runners at a higher rate), so the app builds on Xcode Cloud instead
  visibility = "private"

  # merged locally with `git merge --no-ff`
  allow_merge_commit = true

  archive_on_destroy = true

  has_issues = true
}
