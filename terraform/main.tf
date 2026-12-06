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










