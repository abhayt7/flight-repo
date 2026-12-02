output "vpc_id" {
  value = aws_vpc.main.id
}
output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}
output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}
output "eks_cluster_name" {
  value = aws_eks_cluster.main.name
}
output "eks_cluster_endpoint" {
  value = aws_eks_cluster.main.endpoint
}
output "ecr_repository_urls" {
  value = { for k, v in aws_ecr_repository.app : k => v.repository_url }
}
output "rds_endpoint" {
  value = aws_db_instance.main.address
}
output "rds_secret_arn" {
  value     = aws_db_instance.main.master_user_secret[0].secret_arn
  sensitive = true
}
