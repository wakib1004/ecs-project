variable "vpc_cidr" {
  type = string
  description = "The CIDR block of the VPC"
}

variable "igw_name" {
  type = string
  description = "The tag name of the Internet Gateway"
}

variable "ngw_name" {
  type = string
  description = "The name tag of the NAT Gateway"
}

variable "route_cidr_block" {
  type = string
  description = "The destination CIDR block for traffic routed through the NAT Gateway"
}

variable "route_table_name" {
  type = string
  description = "The tag name of the route table"
}