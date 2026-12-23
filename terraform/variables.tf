variable "region" {
  type        = string
  description = "The region the AWS Provider is configured with"
  default     = "eu-north-1"
}

variable "alb_alias" {
  type        = string
  description = "Alias pointing to the Application Load Balancer"
}

variable "container_port" {
  type        = number
  description = "Port the container listens on"
}

variable "application_protocol" {
  type        = string
  description = "Protocol used for application traffic"
}

variable "evaluate_target_health" {
  type        = bool
  description = "Wether Route 53 should determine whether to respond to DNS queries using this resource record set by checking the health of the resource record set."
}

variable "ecr_repository_name" {
  type        = string
  description = "Name of the ECR repository."
}

variable "scan_type" {
  type        = string
  description = "ECR registry scanning type."
}

variable "scan_frequency" {
  type        = string
  description = "Frequency of ECR image scanning."
}

