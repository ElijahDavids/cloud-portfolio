provider "aws" {
  region  = "us-east-1"
  profile = "portfolio"

  default_tags {
    tags = {
      Project     = "Cloud Portfolio"
      Environment = "Production"
      ManagedBy   = "Terraform"
    }
  }
}