# [0] providers
terraform {
  required_version = ">= 1.5.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }

    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# [1] VPC
resource "aws_vpc" "main" {
  cidr_block = "10.7.0.0/16"
  enable_dns_support = true
  enable_dns_hostnames = true
  tags = { Name = "ALB+ASG_VPC" }
}

# [2] subnets
resource "aws_subnet" "public_a" {
    vpc_id = aws_vpc.main.id
    cidr_block = "10.7.1.0/24"
    availability_zone = "ap-northeast-2a"
    map_public_ip_on_launch = true
    tags = { Name = "public_a"}
}

resource "aws_subnet" "public_b" {
    vpc_id = aws_vpc.main.id
    cidr_block = "10.7.2.0/24"
    availability_zone = "ap-northeast-2b"
    map_public_ip_on_launch = true
    tags = { Name = "public_b"}
}

# [3] igw
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags = { Name = "igw"}
}

# [4] route table
resource "aws_route_table" "rt" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = {Name = " rt "}
}

# [5] assoc
resource "aws_route_table_association" "public_assoc_a" {
    subnet_id = aws_subnet.public_a.id
    route_table_id = aws_route_table.rt.id
}

resource "aws_route_table_association" "public_assoc_b" {
    subnet_id = aws_subnet.public_b.id
    route_table_id = aws_route_table.rt.id
}