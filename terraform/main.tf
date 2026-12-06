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

resource "aws_vpc" "vikunja-vpc" {
  cidr_block = var.vpc_cidr
}

resource "aws_subnet" "public-subnet-1" {
  vpc_id     = aws_vpc.vikunja-vpc.id
  cidr_block = var.public-subnet-1-cidr

  tags = {
    Name = "public-subnet-1"
  }
}

resource "aws_subnet" "public-subnet-2" {
  vpc_id     = aws_vpc.vikunja-vpc.id
  cidr_block = var.public-subnet-2-cidr

  tags = {
    Name = "public-subnet-2"
  }
}

resource "aws_subnet" "public-subnet-3" {
  vpc_id     = aws_vpc.vikunja-vpc.id
  cidr_block = var.public-subnet-3-cidr

  tags = {
    Name = "public-subnet-3"
  }
}

resource "aws_internet_gateway" "vikunja-igw" {
  vpc_id = aws_vpc.vikunja-vpc.id

  tags = {
    Name = "vikunja-igw"
  }
}


resource "aws_route_table" "vikunja-rt" {
  vpc_id = aws_vpc.vikunja-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.vikunja-igw.id
  }

  tags = {
    Name = var.vikunja-rt-tag
  }
}

resource "aws_route_table_association" "vikunja-rt-public-subnet-1" {
  subnet_id      = aws_subnet.public-subnet-1.id
  route_table_id = aws_route_table.vikunja-rt.id
}

resource "aws_route_table_association" "vikunja-rt-public-subnet-2" {
  subnet_id      = aws_subnet.public-subnet-2.id
  route_table_id = aws_route_table.vikunja-rt.id
}

resource "aws_route_table_association" "vikunja-rt-public-subnet-3" {
  subnet_id      = aws_subnet.public-subnet-3.id
  route_table_id = aws_route_table.vikunja-rt.id
}

resource "aws_route53_zone" "main" {
  name = var.alb-custom-domain
}

resource "aws_acm_certificate" "main" {
  domain_name       = var.alb-custom-domain
  validation_method = var.validation-method
}




