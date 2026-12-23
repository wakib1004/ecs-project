output "alb_sg_id" {
  description = "Security group for the Application Load Balancer"
  value       = aws_security_group.alb.id
}

output "ecs_task_sg_id" {
  description = "Security group for an ECS task"
  value       = aws_security_group.ecs_task.id
}

output "database_sg_id" {
  description = "Security group for the database"
  value       = aws_security_group.database.id
}