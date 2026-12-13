variable "region" {
    type = string
    description = "The region the AWS Provider is configured with"
    default = "eu-north-1"
}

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
  description = "The destination CIDR block for traffic routed through the Internet Gateway"
}

variable "route_table_name" {
  type = string
  description = "The tag name of the route table"
}

variable "alb_alias" {
  type = string
  description = "Custom domain name pointing to the Application Load Balancer"
}

variable "validation-method" {
  type = string
  description = "The method for validating domain ownership"
}

variable "alb_sg_name" {
  type = string
  description = "The name of the security group for the Application Load Balancer"
}

variable "alb_sg_description" {
  type = string
  description = "The description of the security group for the Application Load Balancer"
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

variable "target_group_name" {
  type = string
  description = "Name of the target group"
}

variable "health_check_path" {
  type = string
  description = "Destination for the health check request"
}

variable "alb_name" {
  type        = string
  description = "Name of the Application Load Balancer."
}

variable "ssl_policy" {
  type        = string
  description = "SSL policy used by the HTTPS listener."
}

variable "evaluate_target_health" {
  type = bool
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

variable "efs_name" {
  type        = string
  description = "Name tag assigned to the EFS filesystem."
}

variable "efs_files_root_path" {
  type        = string
  description = "Root directory for the EFS files access point."
}

variable "efs_db_root_path" {
  type        = string
  description = "Root directory for the EFS database access point."
}

variable "nonroot_user_gid" {
  type        = number
  description = "Group ID for the non-root container user."
}

variable "nonroot_user_uid" {
  type        = number
  description = "User ID for the non-root container user."
}

variable "task_role_policy_name" {
  type        = string
  description = "Name of the ECS task IAM policy."
}

variable "task_role_name" {
  type        = string
  description = "Name of the ECS task IAM role."
}

variable "task_execution_role_name" {
  type        = string
  description = "Name of the ECS task execution IAM role."
}

variable "task_definition_family" {
  type        = string
  description = "Family name of the ECS task definition."
}

variable "task_cpu" {
  type        = number
  description = "CPU units allocated to the ECS task."
}

variable "task_memory" {
  type        = number
  description = "Memory in MiB allocated to the ECS task."
}

variable "files_volume_name" {
  type        = string
  description = "Name of the ECS EFS files volume."
}

variable "db_volume_name" {
  type        = string
  description = "Name of the ECS EFS database volume."
}

variable "container_name" {
  type        = string
  description = "Name of the ECS application container."
}

variable "image_tag" {
  type        = string
  description = "Docker image tag used for deployment."
}

variable "container_files_path" {
  type        = string
  description = "Container mount path for application files."
}

variable "container_database_path" {
  type        = string
  description = "Container mount path for the database."
}

variable "ecs_cluster_name" {
  type = string
  description = "Name of the ECS cluster"
}

variable "ecs_service_name" {
  type = string
  description = "Name of the ECS service"
}

variable "launch_type" {
  type = string
  description = "Launch type on which to run the service"
}

variable "platform_version" {
  type = string
  description = "Platform version on which to run the service"
}

variable "desired_count" {
  type = number
  description = "Number of instances of the task definition to place and keep running"
}

variable "enable_execute_command" {
  type = bool
  description = "Whether to enable Amazon ECS Exec for the tasks within the service"
}

locals {
  ecr_repository_url = aws_ecr_repository.main.repository_url
}

