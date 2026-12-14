variable "vpc_cidr" {
  type = string
  description = "The CIDR block of the VPC"
}

variable "subnet_private_1_cidr" {
  type        = string
  description = "The CIDR block of private_subnet_1"
}

variable "subnet_private_1_az" {
  type        = string
  description = "The Availability Zone for the subnet private_1"
}

variable "subnet_private_1_name" {
  type        = string
  description = "The tag name of private_subnet_1"
  default = "private-1"
}

variable "subnet_private_2_cidr" {
  type        = string
  description = "The CIDR block of private_subnet_2"
}

variable "subnet_private_2_az" {
  type        = string
  description = "The Availability Zone for the subnet private_2"
}

variable "subnet_private_2_name" {
  type        = string
  description = "The tag name of private_subnet_2"
  default = "private-2"
}

variable "subnet_private_3_cidr" {
  type        = string
  description = "The CIDR block of private_subnet_3"
}

variable "subnet_private_3_az" {
  type        = string
  description = "The Availability Zone for the subnet private_3"
}

variable "subnet_private_3_name" {
  type        = string
  description = "The tag name of private_subnet_3"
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