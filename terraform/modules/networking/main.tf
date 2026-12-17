resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
  enable_dns_hostnames = true
}

resource "aws_subnet" "public_subnets" {
 count             = length(local.public_subnet_cidrs)
 vpc_id            = aws_vpc.main.id
 cidr_block        = element(local.public_subnet_cidrs, count.index)
 availability_zone = element(local.azs, count.index)
 
 tags = {
   Name = "public-subnet-${count.index + 1}"
 }
}

resource "aws_subnet" "private_subnets" {
 count             = length(local.private_subnet_cidrs)
 vpc_id            = aws_vpc.main.id
 cidr_block        = element(local.private_subnet_cidrs, count.index)
 availability_zone = element(local.azs, count.index)
 
 tags = {
   Name = "private-subnet-${count.index + 1}"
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

resource "aws_route_table_association" "private_subnets" {
 count = length(local.private_subnet_cidrs)
 subnet_id      = element(aws_subnet.private_subnets[*].id, count.index)
 route_table_id = aws_route_table.main.id
}

resource "aws_route_table" "second_rt" {
 vpc_id = aws_vpc.main.id
 
 route {
   cidr_block = "0.0.0.0/0"
   gateway_id = aws_internet_gateway.main.id
 }
 
 tags = {
   Name = "2nd Route Table"
 }
}

resource "aws_route_table_association" "public_subnet_asso" {
 count = length(local.public_subnet_cidrs)
 subnet_id      = element(aws_subnet.public_subnets[*].id, count.index)
 route_table_id = aws_route_table.second_rt.id
}