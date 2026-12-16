output "efs_file_system_arn" {
  description = "ARN of the EFS file system"
  value = aws_efs_file_system.main.arn
}

output "efs_file_system_id" {
  description = "ID of the EFS file system"
  value = aws_efs_file_system.main.id
}

output "efs_access_point_files_id" {
  description = "ID of EFS access point named files"
  value = aws_efs_access_point.files.id
}

output "efs_access_point_db_id" {
  description = "ID of EFS access point named db"
  value = aws_efs_access_point.db.id
}