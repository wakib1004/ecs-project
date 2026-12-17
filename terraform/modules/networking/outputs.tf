output "vpc_id" {
  description = "ID of the VPC"
  value = aws_vpc.main.id
}

output "private_1_subnet_id" {
  description = "ID of private_1 subnet"
  value = aws_subnet.private_1.id
}

output "private_2_subnet_id" {
  description = "ID of private_2 subnet"
  value = aws_subnet.private_2.id
}

output "private_3_subnet_id" {
  description = "ID of private_3 subnet"
  value = aws_subnet.private_3.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value = aws_subnet.public_subnets[*].id
}