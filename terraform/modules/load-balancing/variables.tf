variable "target_group_port" {
  type = number
  description = "Port number where targets receive traffic"
}

variable "vpc_id" {
  type = string
  description = "ID of the VPC"
}

variable "security_groups" {
  type = list(string)
  description = "List of security group IDs to assign to the Application Load Balancer"
}

variable "subnets" {
  type = list(string)
  description = "List of subnet IDs to attach to the Application Load Balancer "
}

variable "ssl_policy" {
  type        = string
  description = "SSL policy used by the HTTPS listener."
  default = "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09"
}

variable "acm_certificate_validation_arn" {
  type = string
  description = "ARN of the validated ACM certificate"
}