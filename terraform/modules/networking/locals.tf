locals {
azs = ["eu-north-1a", "eu-north-1b", "eu-north-1c"]
public_subnet_cidrs = ["10.0.0.0/25", "10.0.0.128/25", "10.0.1.0/25"]
private_subnet_cidrs = ["10.0.1.128/25", "10.0.2.0/25", "10.0.2.128/25"]
}