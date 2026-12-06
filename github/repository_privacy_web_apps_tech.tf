resource "github_repository" "privacy_web_apps_tech" {
  name         = "privacy.web-apps.tech"
  description  = "Privacy policy for nasa9084's iOS apps (Kanaria, Wherebook)"
  homepage_url = "https://privacy.web-apps.tech/"

  # GitHub Pages on the free plan needs a public repository
  visibility = "public"

  # only allow squash merge
  allow_merge_commit = false
  allow_rebase_merge = false

  archive_on_destroy     = true
  delete_branch_on_merge = true

  has_issues = true
}

# The Pages site was created, but the follow-up call that sets the custom domain and
# https_enforced failed because the certificate was not issued yet, so the resource is
# tainted. Forget it without deleting the site (replacing it would start the certificate
# over), and import it again once the certificate has been issued.
removed {
  from = github_repository_pages.privacy_web_apps_tech

  lifecycle {
    destroy = false
  }
}
