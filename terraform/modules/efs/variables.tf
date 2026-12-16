variable "private_1_subnet_id" {
  type = string
  description = "ID of the subnet to add the mount target private_1 in"
}

variable "efs_sg_id" {
  type = string
  description = "ID of the security group for the EFS mount targets"
}

variable "private_2_subnet_id" {
  type = string
  description = "ID of the subnet to add the mount target private_2 in"
}

variable "private_3_subnet_id" {
  type = string
  description = "ID of the subnet to add the mount target private_3 in"
}

variable "nonroot_user_gid" {
  type        = number
  description = "Group ID for the non-root container user."
}

variable "nonroot_user_uid" {
  type        = number
  description = "User ID for the non-root container user."
}

