variable "efs_file_system_arn" {
  type        = string
  description = "ARN of the EFS file system"
}

variable "efs_file_system_id" {
  type        = string
  description = "ID of the EFS file system"
}

variable "efs_access_point_files_id" {
  type        = string
  description = "ID of the EFS access point named files"
}

variable "efs_access_point_db_id" {
  type        = string
  description = "ID of the EFS access point named db"
}

variable "ecr_repository_url" {
  type        = string
  description = "URL of the ECR repository"
}

variable "image_tag" {
  type        = string
  description = "Docker image tag used for deployment."
}

variable "container_port" {
  type        = number
  description = "Port the container listens on"
}

variable "target_group_arn" {
  type        = string
  description = "ARN of the target group"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "IDs of the private subnets"
}

variable "ecs_task_sg_id" {
  type        = string
  description = "ID of the security group for the ECS tasks"
}