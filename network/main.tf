terraform {
  backend "s3" {
    bucket         = "terraform-state-agvq0"
    key            = "student_14_14/network.tfstate"
    region         = "eu-west-3"
    encrypt        = true
  }
}

provider "aws" {
  region = "eu-west-3"
}

data "aws_vpc" "lab5" {
  filter {
    name   = "tag:Name"
    values = ["Lab5-6"]
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

# Subnets
resource "aws_subnet" "private" {
  vpc_id            = data.aws_vpc.lab5.id
  cidr_block        = "192.168.14.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "student_14_14_Private"
  }
}

resource "aws_subnet" "public_a" {
  vpc_id            = data.aws_vpc.lab5.id
  cidr_block        = "192.168.114.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "student_14_14_Public_a"
  }
}

resource "aws_subnet" "public_b" {
  vpc_id            = data.aws_vpc.lab5.id
  cidr_block        = "192.168.214.0/24"
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Name = "student_14_14_Public_b"
  }
}

# Security Groups
resource "aws_security_group" "public" {
  name        = "student_14_14_public"
  description = "Allow HTTP/HTTPS from internet"
  vpc_id      = data.aws_vpc.lab5.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "internal" {
  name        = "student_14_14_internal"
  description = "Allow HTTP/HTTPS from public SG"
  vpc_id      = data.aws_vpc.lab5.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.public.id]
  }

  ingress {
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.public.id]
  }

    ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.public.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ALB Module
module "alb" {
  source = "./modules/alb"

  vpc_id             = data.aws_vpc.lab5.id
  subnet_ids         = [aws_subnet.public_a.id, aws_subnet.public_b.id]
  security_group_ids = [aws_security_group.public.id]
}
