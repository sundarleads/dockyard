output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.main.id
}

output "private_subnet_ids" {
  description = "IDs of the private workspace subnets."
  value       = aws_subnet.private[*].id
}

output "endpoint_subnet_ids" {
  description = "IDs of the VPC endpoint subnets."
  value       = aws_subnet.endpoint[*].id
}

output "private_route_table_id" {
  description = "ID of the private route table."
  value       = aws_route_table.private.id
}

output "workspace_sg_id" {
  description = "ID of the workspace security group."
  value       = aws_security_group.workspace.id
}

output "endpoint_sg_id" {
  description = "ID of the VPC endpoint security group."
  value       = aws_security_group.endpoint.id
}

output "nat_public_ip" {
  description = "Public IP of the NAT gateway. Give it to sources that allow access by IP address. Null when NAT is off."
  value       = var.enable_nat ? aws_eip.nat[0].public_ip : null
}
