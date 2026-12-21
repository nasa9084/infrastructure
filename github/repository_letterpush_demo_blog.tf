import {
  id = "letterpush-demo-blog"
  to = github_repository.letterpush_demo_blog
}

# A made-up Hugo blog for trying Letterpush; App Review connects to it with a token scoped to this repository only
resource "github_repository" "letterpush_demo_blog" {
  name        = "letterpush-demo-blog"
  description = "Sample Hugo blog for trying Letterpush (used for App Review)"

  # created public; nothing in it is private (posts pushed while trying the app land here too)
  visibility = "public"

  # only allow squash merge
  allow_merge_commit = false
  allow_rebase_merge = false

  archive_on_destroy     = true
  delete_branch_on_merge = true

  has_issues   = false
  has_projects = false
  has_wiki     = false
}
