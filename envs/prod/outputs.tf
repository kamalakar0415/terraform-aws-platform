output "vpc_id" {
  description = "ID of the prod VPC"
  value       = module.vpc.vpc_id
}

output "nat_public_ips" {
  description = "Outbound IPs to give partners for allow-listing"
  value       = module.vpc.nat_public_ips
}

output "cluster_name" {
  description = "Name of the prod EKS cluster"
  value       = module.eks.cluster_name
}

output "kubeconfig_command" {
  description = "Run this to point kubectl at the cluster"
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name}"
}
