terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
}

resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
  enable_dns_hostnames = true
}

resource "aws_subnet" "private_1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = var.subnet_private_1_cidr
  availability_zone = var.subnet_private_1_az

  tags = {
    Name = var.subnet_private_1_name
  }
}

resource "aws_subnet" "private_2" {
  vpc_id     = aws_vpc.main.id
  cidr_block = var.subnet_private_2_cidr
  availability_zone = var.subnet_private_2_az

  tags = {
    Name = var.subnet_private_2_name
  }
}

resource "aws_subnet" "private_3" {
  vpc_id     = aws_vpc.main.id
  cidr_block = var.subnet_private_3_cidr
  availability_zone = var.subnet_private_3_az

  tags = {
    Name = var.subnet_private_3_name
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = var.igw_name
  }
}

resource "aws_nat_gateway" "main" {
  vpc_id = aws_vpc.main.id
  availability_mode = "regional"

  tags = {
    Name = var.ngw_name
  }

  depends_on = [aws_internet_gateway.main]
}

resource "aws_route_table" "main" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = var.route_cidr_block
    gateway_id = aws_nat_gateway.main.id
  }

  tags = {
    Name = var.route_table_name
  }
}

resource "aws_route_table_association" "private_subnet_1" {
  subnet_id      = aws_subnet.private_1.id
  route_table_id = aws_route_table.main.id
}

resource "aws_route_table_association" "private_subnet_2" {
  subnet_id      = aws_subnet.private_2.id
  route_table_id = aws_route_table.main.id
}

resource "aws_route_table_association" "private_subnet_3" {
  subnet_id      = aws_subnet.private_3.id
  route_table_id = aws_route_table.main.id
}

resource "aws_route53_zone" "main" {
  name = var.alb_alias
}

resource "aws_acm_certificate" "main" {
  domain_name       = var.alb_alias
  validation_method = var.validation-method

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.main.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = aws_route53_zone.main.zone_id
}

resource "aws_acm_certificate_validation" "main" {
  certificate_arn         = aws_acm_certificate.main.arn
  validation_record_fqdns = [for record in aws_route53_record.cert_validation : record.fqdn]
}

resource "aws_security_group" "alb" {
  name        = var.alb_sg_name
  description = var.alb_sg_description
  vpc_id      = aws_vpc.main.id
}

resource "aws_security_group" "ecs_task" {
  name        = var.ecs_task_sg_name
  description = var.ecs_task_sg_description
  vpc_id      = aws_vpc.main.id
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
  vpc_id      = aws_vpc.main.id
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

resource "aws_lb_target_group" "main" {
  name        = var.target_group_name
  port        = var.container_port
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = aws_vpc.main.id

  health_check {
    path = var.health_check_path
    protocol = "HTTP"
  }
}

resource "aws_lb" "main" {
  name               = var.alb_name
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = [aws_subnet.private_1.id, aws_subnet.private_2.id, aws_subnet.private_3.id]
}

resource "aws_lb_listener" "main" {
  load_balancer_arn = aws_lb.main.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = var.ssl_policy
  certificate_arn   = aws_acm_certificate_validation.main.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }
}

resource "aws_route53_record" "alb_alias" {
  zone_id = aws_route53_zone.main.zone_id
  name    = var.alb_alias
  type    = "A"

  alias {
    name                   = aws_lb.main.dns_name
    zone_id                = aws_lb.main.zone_id
    evaluate_target_health = var.evaluate_target_health
  }
}

resource "aws_ecr_repository" "main" {
  name = var.ecr_repository_name
}

resource "aws_ecr_registry_scanning_configuration" "main" {
  scan_type = var.scan_type

  rule {
    scan_frequency = var.scan_frequency
    repository_filter {
      filter      = aws_ecr_repository.main.name
      filter_type = "WILDCARD"
    }
  }
}

resource "aws_efs_file_system" "main" {
  tags = {
    Name = var.efs_name
  }
}

resource "aws_efs_mount_target" "private_1" {
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = aws_subnet.private_1.id
  security_groups = [aws_security_group.efs.id]
}

resource "aws_efs_mount_target" "private_2" {
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = aws_subnet.private_2.id
  security_groups = [aws_security_group.efs.id]
}

resource "aws_efs_mount_target" "private_3" {
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = aws_subnet.private_3.id
  security_groups = [aws_security_group.efs.id]
}

resource "aws_efs_access_point" "files" {
  file_system_id = aws_efs_file_system.main.id
  root_directory {
    path = var.efs_files_root_path

    creation_info {
      owner_gid = var.nonroot_user_gid
      owner_uid = var.nonroot_user_uid
      permissions = 700
    }
  }

  posix_user {
    gid = var.nonroot_user_gid
    uid = var.nonroot_user_uid
  }
}

resource "aws_efs_access_point" "db" {
  file_system_id = aws_efs_file_system.main.id

  root_directory {
    path = var.efs_db_root_path

    creation_info {
      owner_gid   = var.nonroot_user_gid
      owner_uid   = var.nonroot_user_uid
      permissions = 700
    }
  }

  posix_user {
    gid = var.nonroot_user_gid
    uid = var.nonroot_user_uid
  }
}

resource "aws_iam_policy" "main" {
  name = var.task_role_policy_name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "elasticfilesystem:ClientMount",
          "elasticfilesystem:ClientWrite"
        ]
        Effect   = "Allow"
        Resource = aws_efs_file_system.main.arn
      },
    ]
  })
}

data "aws_iam_policy_document" "ecs_task_trust" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "task" {
  name = var.task_role_name
  assume_role_policy = data.aws_iam_policy_document.ecs_task_trust.json
}

resource "aws_iam_role_policy_attachment" "task" {
  role       = aws_iam_role.task.name
  policy_arn = aws_iam_policy.main.arn
}

resource "aws_iam_role" "task_execution" {
  name = var.task_execution_role_name
  assume_role_policy = data.aws_iam_policy_document.ecs_task_trust.json 
}

resource "aws_iam_role_policy_attachment" "task_execution" {
  role       = aws_iam_role.task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_ecs_task_definition" "main" {
  family = var.task_definition_family
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu = var.task_cpu
  memory = var.task_memory

  task_role_arn = aws_iam_role.task.arn
  execution_role_arn = aws_iam_role.task_execution.arn

  volume {
    name = var.files_volume_name

    efs_volume_configuration {
      file_system_id = aws_efs_file_system.main.id
      transit_encryption = "ENABLED"
      authorization_config {
        access_point_id = aws_efs_access_point.files.id
        iam = "ENABLED"
      }
    }
  }

  volume {
    name = var.db_volume_name

    efs_volume_configuration {
      file_system_id = aws_efs_file_system.main.id
      transit_encryption = "ENABLED"
      authorization_config {
        access_point_id = aws_efs_access_point.db.id
        iam = "ENABLED"
      }
    }
  }

    container_definitions = jsonencode([
    {
      name      = var.container_name
      image     = "${local.ecr_repository_url}:${var.image_tag}"
      essential = true
      readonlyRootFilesystem = true 
      portMappings = [  
        {
          containerPort = var.container_port
          hostPort      = var.container_port 
          protocol = "tcp"
        }
      ]
      appProtocol = "HTTP" 

      mountPoints = [
        {
           sourceVolume  = var.files_volume_name 
           containerPath = var.container_files_path
        },
        {
           sourceVolume  = var.db_volume_name
           containerPath = var.container_database_path
        }
      ]

    }
  ])

  runtime_platform {
  operating_system_family = "LINUX"
}

}

resource "aws_ecs_cluster" "main" {
  name = var.ecs_cluster_name
}

resource "aws_ecs_service" "main" {
  name            = var.ecs_service_name
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.main.arn
  launch_type = var.launch_type
  platform_version = var.platform_version
  desired_count   = var.desired_count
  enable_execute_command = var.enable_execute_command

  load_balancer {
    target_group_arn = aws_lb_target_group.main.arn
    container_name   = var.container_name
    container_port   = var.container_port
  }

  network_configuration {
    subnets = [aws_subnet.private_1.id, aws_subnet.private_2.id, aws_subnet.private_3.id]
    security_groups = [aws_security_group.ecs_task.id]
    assign_public_ip = true
  }
}