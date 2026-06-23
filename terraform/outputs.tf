output "cluster_endpoint"     { value = aws_eks_cluster.main.endpoint }
output "cluster_name"         { value = aws_eks_cluster.main.name }
output "cluster_version"      { value = aws_eks_cluster.main.version }
output "ecr_repository_url"   { value = aws_ecr_repository.app.repository_url }
output "rds_endpoint"         { value = aws_db_instance.main.endpoint }
output "vpc_id"               { value = aws_vpc.main.id }
output "private_subnet_ids"   { value = aws_subnet.private[*].id }
