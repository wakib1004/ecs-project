variable "region" {
    type = string
    description = "The region the AWS Provider is configured with"
    default = "eu-north-1"
}

variable "vpc_cidr" {
  type = string
  description = "The CIDR block of vikunja-vpc"
}

variable "public-subnet-1-cidr" {
  type = string
  description = "The CIDR block public-subnet-1"
}

variable "public-subnet-2-cidr" {
  type = string
  description = "The CIDR block public-subnet-2"
}

variable "public-subnet-3-cidr" {
  type = string
  description = "The CIDR block public-subnet-3"
}

variable "vikunja-igw-tag" {
  type = string
  description = "The tag name of the Internet Gateway 'vikunja-igw'"
}

variable "vikunja-rt-tag" {
  type = string
  description = "The tag name of the route table 'vikunja-rt'"
}

variable "alb-custom-domain" {
  type = string
  description = "My domain name pointing to the Application Load Balancer"
}

variable "validation-method" {
  type = string
  description = "The method for validating domain ownership"
}