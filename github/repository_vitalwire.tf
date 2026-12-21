# created by hand on 2026-12-21, so take it over instead of creating it
import {
  id = "vitalwire"
  to = github_repository.vitalwire
}

resource "github_repository" "vitalwire" {
  name        = "vitalwire"
  description = "iOS app that sends Apple Health data to your own OpenTelemetry (OTLP) endpoint"

  # Paid app, so the source stays private. GitHub Actions minutes on private repositories count
  # against the plan's quota (macOS runners at a higher rate), so the app builds on Xcode Cloud instead
  visibility = "private"

  # only allow squash merge
  allow_merge_commit = false
  allow_rebase_merge = false

  archive_on_destroy     = true
  delete_branch_on_merge = true

  has_issues = true
}
