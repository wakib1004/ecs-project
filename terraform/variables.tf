variable "region" {
    type = string
    description = "The region the AWS Provider is configured with"
    default = "eu-north-1"
}

variable "vpc_cidr" {
  type = string
  description = "The CIDR block of the VPC"
}

variable "public_subnet_1_cidr" {
  type = string
  description = "The CIDR block of public_subnet_1"
}

variable "public_subnet_1_name" {
  type = string
  description = "The tag name of public_subnet_1"
}

variable "public_subnet_2_cidr" {
  type = string
  description = "The CIDR block of public_subnet_2"
}

variable "public_subnet_2_name" {
  type = string
  description = "The tag name of public_subnet_2"
}

variable "public_subnet_3_cidr" {
  type = string
  description = "The CIDR block of public_subnet_3"
}

variable "public_subnet_3_name" {
  type = string
  description = "The tag name of public_subnet_3"
}

variable "igw_name" {
  type = string
  description = "The tag name of the Internet Gateway"
}

variable "route_cidr_block" {
  type = string
  description = "The destination CIDR block for traffic routed through the Internet Gateway"
}

variable "route_table_name" {
  type = string
  description = "The tag name of the route table"
}

variable "alb-custom-domain" {
  type = string
  description = "My domain name pointing to the Application Load Balancer"
}

variable "validation-method" {
  type = string
  description = "The method for validating domain ownership"
}
