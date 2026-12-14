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