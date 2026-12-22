variable "region" {
  description = "AWS region for this environment"
  type        = string
  default     = "us-east-1"
}

variable "admin_cidrs" {
  description = "CIDRs (office, VPN) allowed to reach the public Kubernetes API endpoint"
  type        = list(string)
  default     = ["203.0.113.0/24"]
}
