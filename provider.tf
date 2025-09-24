# Aurora Global Database Latency Testing Infrastructure
# Updated for Tokyo (primary), Osaka (secondary), US-East-1 (tertiary)
# Using modularized architecture

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Providers for different regions
provider "aws" {
  alias  = "primary"
  region = "ap-northeast-1" # Tokyo
}

provider "aws" {
  alias  = "secondary"
  region = "ap-northeast-3" # Osaka
}

provider "aws" {
  alias  = "tertiary"
  region = "us-east-1" # US East (Virginia)
}
