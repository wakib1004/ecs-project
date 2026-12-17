output "vpc_id" {
  description = "ID of the VPC"
  value = aws_vpc.main.id
}

output "private_subnets_ids" {
  description = "IDs of private subnets"
  value = aws_subnet.private_subnets[*].id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value = aws_subnet.public_subnets[*].id
}