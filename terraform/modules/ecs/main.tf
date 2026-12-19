resource "aws_iam_policy" "main" {
  name = "task_role_policy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "elasticfilesystem:ClientMount",
          "elasticfilesystem:ClientWrite"
        ]
        Effect   = "Allow"
        Resource = var.efs_file_system_arn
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
  name               = "task_role"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_trust.json
}

resource "aws_iam_role_policy_attachment" "task" {
  role       = aws_iam_role.task.name
  policy_arn = aws_iam_policy.main.arn
}

resource "aws_iam_role" "task_execution" {
  name               = "task_execution_role"
  assume_role_policy = data.aws_iam_policy_document.ecs_task_trust.json
}

resource "aws_iam_role_policy_attachment" "task_execution" {
  role       = aws_iam_role.task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_ecs_task_definition" "main" {
  family                   = "vikunja-task-definition"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 512
  memory                   = 1024

  task_role_arn      = aws_iam_role.task.arn
  execution_role_arn = aws_iam_role.task_execution.arn

  volume {
    name = local.files_volume_name

    efs_volume_configuration {
      file_system_id     = var.efs_file_system_id
      transit_encryption = "ENABLED"
      authorization_config {
        access_point_id = var.efs_access_point_files_id
        iam             = "ENABLED"
      }
    }
  }

  volume {
    name = local.db_volume_name

    efs_volume_configuration {
      file_system_id     = var.efs_file_system_id
      transit_encryption = "ENABLED"
      authorization_config {
        access_point_id = var.efs_access_point_db_id
        iam             = "ENABLED"
      }
    }
  }

  container_definitions = jsonencode([
    {
      name                   = local.container_name
      image                  = "${var.ecr_repository_url}:${var.image_tag}"
      essential              = true
      readonlyRootFilesystem = true
      environment = [
        { name = "VIKUNJA_SERVICE_JWTSECRET", value = "some-long-random-string" },
      ]
      portMappings = [
        {
          containerPort = var.container_port
          hostPort      = var.container_port
          protocol      = "tcp"
        }
      ]
      appProtocol = "HTTP"

      mountPoints = [
        {
          sourceVolume  = local.files_volume_name
          containerPath = "/app/files"
        },
        {
          sourceVolume  = local.db_volume_name
          containerPath = "/db"
        }
      ]

    }
  ])

  runtime_platform {
    operating_system_family = "LINUX"
  }

}

resource "aws_ecs_cluster" "main" {
  name = "vikunja-ecs-cluster"
}

resource "aws_ecs_service" "main" {
  name                   = "vikunja-ecs-service"
  cluster                = aws_ecs_cluster.main.id
  task_definition        = aws_ecs_task_definition.main.arn
  launch_type            = "FARGATE"
  desired_count          = 3
  enable_execute_command = true

  load_balancer {
    target_group_arn = var.target_group_arn
    container_name   = local.container_name
    container_port   = var.container_port
  }

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.ecs_task_sg_id]
    assign_public_ip = true
  }
}