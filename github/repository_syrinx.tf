resource "github_repository" "syrinx" {
  name        = "syrinx"
  description = "Kana-kanji conversion engine in pure Swift"

  # the standard GitHub Actions runners are free for public repositories
  visibility = "public"

  # a new repository: start it with a README so that branches can be pushed
  auto_init = true

  # only allow squash merge
  allow_merge_commit = false
  allow_rebase_merge = false

  archive_on_destroy     = true
  delete_branch_on_merge = true

  has_issues   = true
  has_projects = true
  has_wiki     = true
}
