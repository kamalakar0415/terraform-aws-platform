variable "name" {
  description = "Name prefix for every resource in the VPC"
  type        = string
}

variable "cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "azs" {
  description = "Availability zones to spread subnets across"
  type        = list(string)
}

variable "public_subnets" {
  description = "One public subnet CIDR per availability zone"
  type        = list(string)
}

variable "private_subnets" {
  description = "One private subnet CIDR per availability zone"
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "Use one NAT gateway for all AZs (cheaper, for non-prod) instead of one per AZ"
  type        = bool
  default     = true
}

variable "cluster_name" {
  description = "EKS cluster name, used for the subnet discovery tags"
  type        = string
}

variable "flow_log_retention_days" {
  description = "How long to keep VPC flow logs"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Extra tags for every resource"
  type        = map(string)
  default     = {}
}
