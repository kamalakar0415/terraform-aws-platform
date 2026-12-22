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
    key          = "platform/prod/terraform.tfstate"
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
  name = "platform-prod"

  tags = {
    Project     = "terraform-aws-platform"
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}

module "vpc" {
  source = "../../modules/vpc"

  name         = local.name
  cluster_name = local.name
  cidr         = "10.20.0.0/16"
  azs          = ["${var.region}a", "${var.region}b", "${var.region}c"]

  public_subnets  = ["10.20.0.0/22", "10.20.4.0/22", "10.20.8.0/22"]
  private_subnets = ["10.20.32.0/19", "10.20.64.0/19", "10.20.96.0/19"]

  # One NAT gateway per AZ, so losing an AZ does not cut off the others.
  single_nat_gateway      = false
  flow_log_retention_days = 90
}

module "eks" {
  source = "../../modules/eks"

  cluster_name = local.name
  subnet_ids   = module.vpc.private_subnet_ids

  # Only the office/VPN range can reach the API from outside the VPC.
  public_access_cidrs = var.admin_cidrs

  node_instance_types = ["m6i.large"]
  node_capacity_type  = "ON_DEMAND"
  node_min_size       = 3
  node_desired_size   = 3
  node_max_size       = 6
  log_retention_days  = 90
}
