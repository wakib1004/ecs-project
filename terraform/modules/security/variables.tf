variable "alb_sg_name" {
  type = string
  description = "The name of the security group for the Application Load Balancer"
}

variable "alb_sg_description" {
  type = string
  description = "The description of the security group for the Application Load Balancer"
}

variable "vpc_id" {
  type = string
  description = "ID of the VPC"
}

variable "ecs_task_sg_name" {
  type = string
  description = "The name of the security group for the ECS tasks"
}

variable "ecs_task_sg_description" {
  type = string
  description = "The description of the security group for the ECS tasks"
}

variable "alb_https_ingress_cidr_ipv4" {
  type = string
  description = "The IPv4 CIDR block allowed to access the ALB over HTTPS"
}

variable "alb_https_egress_cidr" {
  type        = string
  description = "CIDR block allowed for ALB HTTPS egress traffic"
}

variable "container_port" {
  type        = number
  description = "Port the container listens on"
}

variable "application_protocol" {
  type        = string
  description = "Protocol used for application traffic"
}

variable "efs_sg_name" {
  type        = string
  description = "Name of the security group for EFS"
}

variable "efs_sg_description" {
  type        = string
  description = "Description of the security group for EFS"
}