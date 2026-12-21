# created by hand on 2026-12-21, so take it over instead of creating it
import {
  id = "vitalwire"
  to = github_repository.vitalwire
}

resource "github_repository" "vitalwire" {
  name        = "vitalwire"
  description = "iOS app that sends Apple Health data to your own OpenTelemetry (OTLP) endpoint"

  # public by choice, though the app is paid; it builds on Xcode Cloud like Gaudget
  visibility = "public"

  # only allow squash merge
  allow_merge_commit = false
  allow_rebase_merge = false

  archive_on_destroy     = true
  delete_branch_on_merge = true

  has_issues = true
}
