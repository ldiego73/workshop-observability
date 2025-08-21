output "cluster_id" {
  description = "EKS cluster ID"
  value       = aws_eks_cluster.main.cluster_id
}

output "cluster_arn" {
  description = "EKS cluster ARN"
  value       = aws_eks_cluster.main.arn
}

output "cluster_endpoint" {
  description = "EKS cluster endpoint"
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_version" {
  description = "EKS cluster Kubernetes version"
  value       = aws_eks_cluster.main.version
}

output "cluster_security_group_id" {
  description = "Security group ID attached to the EKS cluster"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "cluster_certificate_authority_data" {
  description = "Base64 encoded certificate data required to communicate with the cluster"
  value       = aws_eks_cluster.main.certificate_authority[0].data
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.main.name
}

output "installed_addons" {
  description = "List of installed EKS addons"
  value = {
    coredns        = aws_eks_addon.coredns.addon_name
    vpc_cni        = aws_eks_addon.vpc_cni.addon_name
    kube_proxy     = aws_eks_addon.kube_proxy.addon_name
    ebs_csi_driver = aws_eks_addon.aws_ebs_csi_driver.addon_name
  }
}

output "ecr_repository_urls" {
  description = "URLs of the ECR repositories"
  value       = var.create_ecr_repositories ? aws_ecr_repository.repositories[*].repository_url : []
}

output "ecr_repository_arns" {
  description = "ARNs of the ECR repositories"
  value       = var.create_ecr_repositories ? aws_ecr_repository.repositories[*].arn : []
}

output "ecr_repository_names" {
  description = "Names of the ECR repositories"
  value       = var.create_ecr_repositories ? aws_ecr_repository.repositories[*].name : []
}
