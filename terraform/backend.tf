terraform {
  backend "s3" {
    bucket       = "elijahdavids-terraform-state-015989640671"
    key          = "portfolio/production/terraform.tfstate"
    region       = "us-east-1"
    profile      = "portfolio"
    encrypt      = true
    use_lockfile = true
  }
}