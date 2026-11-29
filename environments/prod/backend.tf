terraform {
  backend "s3" {
    bucket       = "cloud5-tfstate-020139096459"
    key          = "prod/terraform.tfstate"
    region       = "eu-west-3"
    encrypt      = true
    use_lockfile = true
  }
}

