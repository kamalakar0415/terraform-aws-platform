terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }

  # State lives in the bucket created by bootstrap/. Locking uses an S3 lock file.
  #   terraform init -backend-config="bucket=<state-bucket>"
  backend "s3" {
    key          = "platform/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = local.tags
  }
}

locals {
  name = "platform-dev"

  tags = {
    Project     = "terraform-aws-platform"
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

module "vpc" {
  source = "../../modules/vpc"

  name         = local.name
  cluster_name = local.name
  cidr         = "10.10.0.0/16"
  azs          = ["${var.region}a", "${var.region}b"]

  public_subnets  = ["10.10.0.0/22", "10.10.4.0/22"]
  private_subnets = ["10.10.32.0/19", "10.10.64.0/19"]

  # One NAT gateway keeps dev cheap.
  single_nat_gateway = true
}

module "eks" {
  source = "../../modules/eks"

  cluster_name = local.name
  subnet_ids   = module.vpc.private_subnet_ids

  node_instance_types = ["t3.medium"]
  node_capacity_type  = "SPOT"
  node_min_size       = 1
  node_desired_size   = 2
  node_max_size       = 3
}
