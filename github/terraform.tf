terraform {
  required_version = "~> 1.17.0"

  cloud {
    organization = "nasa9084"

    workspaces {
      name = "github"
    }
  }

  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.13.0"
    }
  }
}

provider "github" {
  owner = "nasa9084"
}
