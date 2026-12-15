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

module "networking" {
  source = "./modules/networking"

  vpc_cidr = "10.0.0.0/22"

  subnet_private_1_cidr = "10.0.0.0/24"
  subnet_private_1_az   = "eu-north-1a"
  subnet_private_1_name = "private_subnet_1"

  subnet_private_2_cidr = "10.0.1.0/24"
  subnet_private_2_az   = "eu-north-1b"
  subnet_private_2_name = "private_subnet_2"

  subnet_private_3_cidr = "10.0.2.0/24"
  subnet_private_3_az   = "eu-north-1c"
  subnet_private_3_name = "private_subnet_3"

  igw_name = "vikunja-igw"

  ngw_name = "vikunja-ngw"

  route_cidr_block = "0.0.0.0/0"
  route_table_name = "vikunja-rt"
}

resource "aws_route53_zone" "main" {
  name = var.alb_alias
}

module "acm" {
  source = "./modules/acm"

  alb_alias = var.alb_alias
  route53_zone_id = aws_route53_zone.main.zone_id
}

module "security" {
  source = "./modules/security"

  vpc_id = module.networking.vpc_id
  alb_sg_name        = "alb_sg"
  alb_sg_description = "Allow inbound HTTPS from anywhere and outbound HTTPS traffic to anywhere and outbound traffic to the application"

  ecs_task_sg_name        = "ecs_task_sg"
  ecs_task_sg_description = "Allow inbound traffic to the application from the alb_sg security group and allow all outbound traffic"

  alb_https_ingress_cidr_ipv4 = "0.0.0.0/0"
  alb_https_egress_cidr       = "0.0.0.0/0"
  container_port              = var.container_port
  application_protocol        = "tcp"

  efs_sg_name        = "efs_sg"
  efs_sg_description = "Allow inbound NFS traffic from the ECS tasks"
}

resource "aws_lb_target_group" "main" {
  name        = var.target_group_name
  port        = var.container_port
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = module.networking.vpc_id

  health_check {
    path = var.health_check_path
    protocol = "HTTP"
  }
}

resource "aws_lb" "main" {
  name               = var.alb_name
  internal           = false
  load_balancer_type = "application"
  security_groups    = [module.security.alb_sg_id]
  subnets            = [module.networking.private_1_subnet_id, module.networking.private_2_subnet_id, module.networking.private_3_subnet_id]
}

resource "aws_lb_listener" "main" {
  load_balancer_arn = aws_lb.main.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = var.ssl_policy
  certificate_arn   = module.acm.acm_certificate_validation_arn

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
  subnet_id       = module.networking.private_1_subnet_id
  security_groups = [module.security.efs_sg_id]
}

resource "aws_efs_mount_target" "private_2" {
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = module.networking.private_2_subnet_id
  security_groups = [module.security.efs_sg_id]
}

resource "aws_efs_mount_target" "private_3" {
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = module.networking.private_3_subnet_id
  security_groups = [module.security.efs_sg_id]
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

# resource "aws_ecs_cluster" "main" {
#   name = var.ecs_cluster_name
# }

# resource "aws_ecs_service" "main" {
#   name            = var.ecs_service_name
#   cluster         = aws_ecs_cluster.main.id
#   task_definition = aws_ecs_task_definition.main.arn
#   launch_type = var.launch_type
#   platform_version = var.platform_version
#   desired_count   = var.desired_count
#   enable_execute_command = var.enable_execute_command

#   load_balancer {
#     target_group_arn = aws_lb_target_group.main.arn
#     container_name   = var.container_name
#     container_port   = var.container_port
#   }

#   network_configuration {
#     subnets = [module.networking.private_1_subnet_id, module.networking.private_2_subnet_id, module.networking.private_3_subnet_id]
#     security_groups = [module.security.ecs_task_sg_id]
#     assign_public_ip = true
#   }
# }