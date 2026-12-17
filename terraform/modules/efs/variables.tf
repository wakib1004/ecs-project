variable "efs_sg_id" {
  type = string
  description = "ID of the security group for the EFS mount targets"
}

variable "private_subnet_ids" {
  type = list(string)
  description = "IDs of the private subnets"
}

variable "nonroot_user_gid" {
  type        = number
  description = "Group ID for the non-root container user."
}

variable "nonroot_user_uid" {
  type        = number
  description = "User ID for the non-root container user."
}

