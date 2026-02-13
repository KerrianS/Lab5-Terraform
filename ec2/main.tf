terraform {
  backend "s3" {
    bucket         = "terraform-state-agvq0"
    key            = "student_14_14/ec2.tfstate"
    region         = "eu-west-3"
    encrypt        = true
  }
}

provider "aws" {
  region = "eu-west-3"
}

# Data Sources for Network Resources
data "aws_subnet" "private" {
  filter {
    name   = "tag:Name"
    values = ["student_14_14_Private"]
  }
}

data "aws_security_group" "internal" {
  filter {
    name   = "group-name"
    values = ["student_14_14_internal"]
  }
}

data "aws_lb_target_group" "nginx" {
  name = "student-14-14-nginx-tg"
}

data "aws_lb_target_group" "tomcat" {
  name = "student-14-14-tomcat-tg"
}

# AMIs
data "aws_ami" "nginx" {
  most_recent = true
  owners      = ["979382823631"] # Bitnami
  
  filter {
    name   = "name"
    values = ["bitnami-nginx-*"]
  }
  
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_ami" "tomcat" {
  most_recent = true
  owners      = ["979382823631"] # Bitnami

  filter {
    name   = "name"
    values = ["bitnami-tomcat-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}


module "nginx_asg" {
  source = "./modules/asg"

  name               = "student-14-14-nginx"
  ami_id             = data.aws_ami.nginx.id
  instance_type      = "t3.micro"
  min_size           = 2
  max_size           = 2
  subnet_ids         = [data.aws_subnet.private.id]
  security_group_ids = [data.aws_security_group.internal.id]
  target_group_arn   = data.aws_lb_target_group.nginx.arn
}

module "tomcat_asg" {
  source = "./modules/asg"

  name               = "student-14-14-tomcat"
  ami_id             = data.aws_ami.tomcat.id
  instance_type      = "t3.micro"
  min_size           = 2
  max_size           = 2
  subnet_ids         = [data.aws_subnet.private.id]
  security_group_ids = [data.aws_security_group.internal.id]
  target_group_arn   = data.aws_lb_target_group.tomcat.arn
}
