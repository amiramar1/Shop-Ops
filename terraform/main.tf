terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_vpc" "shopops" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "shopops-vpc"
  }
}

resource "aws_internet_gateway" "shopops" {
  vpc_id = aws_vpc.shopops.id

  tags = {
    Name = "shopops-igw"
  }
}

resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.shopops.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name                                = "shopops-public-subnet-a"
    "kubernetes.io/cluster/eks-shopops" = "shared"
    "kubernetes.io/role/elb"            = "1"
  }
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.shopops.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = {
    Name                                = "shopops-public-subnet-b"
    "kubernetes.io/cluster/eks-shopops" = "shared"
    "kubernetes.io/role/elb"            = "1"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.shopops.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.shopops.id
  }

  tags = {
    Name = "shopops-public-route-table"
  }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

output "vpc_id" {
  value = aws_vpc.shopops.id
}

output "public_subnet_ids" {
  value = [
    aws_subnet.public_a.id,
    aws_subnet.public_b.id
  ]
}
