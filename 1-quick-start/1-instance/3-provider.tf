terraform {
  required_version = ">= 1.9.0"

  required_providers {
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.1.0"
    }


    local = {
      source  = "hashicorp/local"
      version = "~> 2.5.3"
    }

    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.9.0"
    }
  }
}

provider "aws" {
  region = "us-west-2"

  default_tags {
    tags = {}
  }
}
