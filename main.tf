terraform {
backend "s3" {
bucket         = "nnebi-terraform-remote-state-2026"
key            = "enterprise-network/terraform.tfstate"
region         = "us-east-1"
dynamodb_table = "terraform-state-locking"
}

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

resource "aws_vpc" "main" {
cidr_block           = "10.0.0.0/16"
enable_dns_hostnames = true
tags = { Name = "Enterprise-VPC" }
}

resource "aws_subnet" "public" {
vpc_id                  = aws_vpc.main.id
cidr_block              = "10.0.1.0/24"
availability_zone       = "us-east-1a"
map_public_ip_on_launch = true
tags = { Name = "Public-Subnet" }
}

resource "aws_subnet" "private" {
vpc_id            = aws_vpc.main.id
cidr_block        = "10.0.2.0/24"
availability_zone = "us-east-1b"
tags = { Name = "Private-Subnet" }
}

resource "aws_internet_gateway" "igw" {
vpc_id = aws_vpc.main.id
tags   = { Name = "Main-IGW" }
}

resource "aws_route_table" "public_rt" {
vpc_id = aws_vpc.main.id
route {
cidr_block = "0.0.0.0/0"
gateway_id = aws_internet_gateway.igw.id
}
}

resource "aws_route_table_association" "public_assoc" {
subnet_id      = aws_subnet.public.id
route_table_id = aws_route_table.public_rt.id
}

resource "aws_security_group" "web_sg" {
name        = "web-server-sg"
description = "Allow HTTP traffic"
vpc_id      = aws_vpc.main.id

ingress {
from_port   = 80
to_port     = 80
protocol    = "tcp"
cidr_blocks = ["0.0.0.0/0"]
}

egress {
from_port   = 0
to_port     = 0
protocol    = "-1"
cidr_blocks = ["0.0.0.0/0"]
}

tags = { Name = "Web-SG" }
}

resource "aws_instance" "web_server" {
ami                    = "ami-0c101f26f147fa7fd"
instance_type          = "t2.micro"
subnet_id              = aws_subnet.public.id
vpc_security_group_ids = [aws_security_group.web_sg.id]

user_data = <<-EOF
#!/bin/bash
yum update -y
yum install -y httpd wget unzip
systemctl start httpd
systemctl enable httpd
# Download a professional HTML template
wget https://www.free-css.com/assets/files/free-css-templates/download/page296/little-fashion.zip
unzip little-fashion.zip
cp -r 2127_little_fashion/* /var/www/html/
systemctl restart httpd
EOF

tags = { Name = "Terraform-Web-Server" }
}

output "public_ip" {
value = aws_instance.web_server.public_ip
}


