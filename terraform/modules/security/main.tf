resource "aws_security_group" "alb" {
  name        = var.alb_sg_name
  description = var.alb_sg_description
  vpc_id      = var.vpc_id
}

resource "aws_security_group" "ecs_task" {
  name        = var.ecs_task_sg_name
  description = var.ecs_task_sg_description
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "alb_allow_https" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = var.alb_https_ingress_cidr_ipv4
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}

resource "aws_vpc_security_group_egress_rule" "alb_allow_https" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = var.alb_https_egress_cidr
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}

resource "aws_vpc_security_group_egress_rule" "alb_allow_application_traffic" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.ecs_task.id
  from_port                    = var.container_port
  ip_protocol                  = var.application_protocol
  to_port                      = var.container_port
}

resource "aws_security_group" "efs" {
  name        = var.efs_sg_name
  description = var.efs_sg_description
  vpc_id      = var.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "efs_allow_ecs_task" {
  security_group_id            = aws_security_group.efs.id
  referenced_security_group_id = aws_security_group.ecs_task.id
  from_port                    = 2049
  ip_protocol                  = "tcp"
  to_port                      = 2049
}

resource "aws_vpc_security_group_ingress_rule" "ecs_task_allow_alb" {
  security_group_id            = aws_security_group.ecs_task.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = var.container_port
  ip_protocol                  = "tcp"
  to_port                      = var.container_port
}

resource "aws_vpc_security_group_egress_rule" "ecs_task_allow_https" {
  security_group_id = aws_security_group.ecs_task.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}

resource "aws_vpc_security_group_egress_rule" "ecs_task_allow_NFS" {
  security_group_id            = aws_security_group.ecs_task.id
  referenced_security_group_id = aws_security_group.efs.id
  from_port                    = 2049
  ip_protocol                  = "tcp"
  to_port                      = 2049
}