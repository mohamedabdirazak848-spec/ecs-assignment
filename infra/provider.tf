terraform {

  backend "s3" {
    bucket       = "threatmod-tfstate-580982411240-eu-west-2-an"
    key          = "ecs/terraform.tfstate"
    region       = "eu-west-2"
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}