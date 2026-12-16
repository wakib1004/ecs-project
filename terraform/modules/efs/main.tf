resource "aws_efs_file_system" "main" {
  tags = {
    Name = "vikunja-efs"
  }
}

resource "aws_efs_mount_target" "private_1" {
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = var.private_1_subnet_id
  security_groups = [var.efs_sg_id]
}

resource "aws_efs_mount_target" "private_2" {
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = var.private_2_subnet_id
  security_groups = [var.efs_sg_id]
}

resource "aws_efs_mount_target" "private_3" {
  file_system_id  = aws_efs_file_system.main.id
  subnet_id       = var.private_3_subnet_id
  security_groups = [var.efs_sg_id]
}

resource "aws_efs_access_point" "files" {
  file_system_id = aws_efs_file_system.main.id
  root_directory {
    path = "/files"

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
    path = "/db"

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