terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.9.0"
    }
  }
}

provider "aws" {
  region  = "us-west-2"
  profile = "sandbox_admin"

  default_tags {
    tags = {
      Cloud       = "aws"
      Environment = "production"
      IaCTool     = "opentofu"
      IaCVersion  = "1.9.1"
      ManagedBy   = "terragrunt"
      Project     = "devopsday"
      Region      = "us-west-2"
    }
  }
}
