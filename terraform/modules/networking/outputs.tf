output "vpc_id" {
  description = "ID of the VPC"
  value = aws_vpc.main.id
}

output "private_1_subnet_id" {
  description = "ID of private_1 subnet"
  value = aws_subnet.private_1
}

output "private_2_subnet_id" {
  description = "ID of private_2 subnet"
  value = aws_subnet.private_2
}

output "private_3_subnet_id" {
  description = "ID of private_3 subnet"
  value = aws_subnet.private_3
}