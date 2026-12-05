variable "region" {
    type = string
    description = "The region the AWS Provider is configured with"
    default = "eu-north-1"
}

variable "vpc_cidr" {
  type = string
  description = "The CIDR block of vikunja-vpc"
}