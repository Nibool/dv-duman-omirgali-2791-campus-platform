terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
  default_tags { tags = { Project = var.prefix } }
}

data "aws_caller_identity" "me" {}
data "aws_availability_zones" "az" { state = "available" }
data "aws_ssm_parameter" "ubuntu" {
  name = "/aws/service/canonical/ubuntu/server/24.04/stable/current/amd64/hvm/ebs-gp3/ami-id"
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  tags                 = { Name = "${var.prefix}-vpc" }
}

resource "aws_subnet" "public" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, 1)
  availability_zone = data.aws_availability_zones.az.names[0]
  tags              = { Name = "${var.prefix}-public" }
}

# Private subnet: no route to the internet gateway.
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, 2)
  availability_zone = data.aws_availability_zones.az.names[0]
  tags              = { Name = "${var.prefix}-private" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "${var.prefix}-igw" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "${var.prefix}-public-rt" }
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = "${var.prefix}-private-rt" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}

# Only HTTP from the internet. No SSH (SSM Session Manager), no 3306, no 6443.
resource "aws_security_group" "node" {
  name        = "${var.prefix}-node-sg"
  description = "k3s node: ingress HTTP only"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP to Traefik ingress"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    description = "Outbound for packages, images, AWS APIs"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "${var.prefix}-node-sg" }
}

resource "aws_instance" "node" {
  ami                    = data.aws_ssm_parameter.ubuntu.value
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.node.id]
  iam_instance_profile   = var.instance_profile
  user_data = templatefile("${path.module}/user_data.sh", {
    repo      = var.github_repo
    app_owner = var.app_owner
    region    = var.region
  })

  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 2 # pods use the instance role
  }
  root_block_device {
    volume_size = 30
    volume_type = "gp3"
    encrypted   = true
  }
  lifecycle { ignore_changes = [ami] }
  tags = { Name = "${var.prefix}-k3s-server" }
}

resource "aws_eip" "node" {
  instance = aws_instance.node.id
  domain   = "vpc"
  tags     = { Name = "${var.prefix}-eip" }
}

resource "aws_ecr_repository" "app" {
  name         = "${var.prefix}-app"
  force_delete = true
  image_scanning_configuration { scan_on_push = true }
}

# Learner Lab denies s3:GetBucketObjectLockConfiguration, which aws_s3_bucket always reads,
# so the buckets are created with the AWS CLI and their settings stay in Terraform.
locals {
  buckets = { for n in ["backups", "files"] : n => "${var.prefix}-${n}-${data.aws_caller_identity.me.account_id}" }
}

resource "terraform_data" "bucket" {
  for_each = local.buckets
  input    = each.value

  provisioner "local-exec" {
    command = "aws s3api head-bucket --bucket ${self.input} 2>/dev/null || aws s3api create-bucket --bucket ${self.input} --region us-east-1"
  }
  provisioner "local-exec" {
    when    = destroy
    command = "aws s3 rb s3://${self.input} --force"
  }
}

resource "aws_s3_bucket_public_access_block" "b" {
  for_each                = terraform_data.bucket
  bucket                  = each.value.output
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "backups" {
  bucket = terraform_data.bucket["backups"].output
  rule {
    id     = "expire-backups"
    status = "Enabled"
    filter {}
    expiration { days = var.backup_retention_days }
  }
}

# Placeholder only: the value is set by ops/set-secrets.sh, never stored in state.
resource "aws_secretsmanager_secret" "app" {
  name                    = "${var.prefix}/app"
  recovery_window_in_days = 0
}
