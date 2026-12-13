# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Bootstraps the AWS account for FusionAuth Free Cloud. See docs/design/2026-12-07-architecture-design.md.
#
# First run (ACM cannot validate certificates until the domain's name servers point at the new zone):
#   1. tofu init
#   2. tofu apply -target=aws_route53_zone.main
#   3. Set the `name_servers` output as the name servers of the domain at its registrar.
#   4. tofu apply

terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.7"
    }
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = { Project = "fusionauth-free-cloud" }
  }
}

variable "region" {
  description = "Region for everything except the CloudFront certificate and CloudFront log delivery, which AWS pins to us-east-1."
  default     = "us-east-2"
}

variable "domain" {
  default = "fusionauth-free.cloud"
}

variable "db_instance_class" {
  description = "The design calls for 64 GiB of memory (db.r8g.2xlarge) to reach 5,000 connections."
  default     = "db.t4g.medium"
}

variable "node_instance_type" {
  default = "m7g.large"
}

variable "node_max_count" {
  default = 12
}

variable "gateway_port" {
  description = "HTTPS port of the Envoy gateway pods."
  default     = 10443
}

data "aws_caller_identity" "current" {}

locals {
  name       = "fafc"
  account_id = data.aws_caller_identity.current.account_id

  # Trust policies for IAM roles, by service.
  assume = {
    for service in ["ec2", "eks", "pods.eks", "monitoring.rds"] : service => jsonencode({
      Version = "2012-10-17"
      Statement = [{
        Effect    = "Allow"
        Principal = { Service = "${service}.amazonaws.com" }
        Action    = ["sts:AssumeRole", "sts:TagSession"]
      }]
    })
  }
}

# Encrypts EKS secrets, RDS storage, and the RDS admin secret.
resource "aws_kms_key" "main" {
  description         = local.name
  enable_key_rotation = true
}

output "name_servers" {
  value = aws_route53_zone.main.name_servers
}

output "distribution_id" {
  value = aws_cloudfront_multitenant_distribution.main.id
}

output "connection_group_id" {
  value = aws_cloudfront_connection_group.main.id
}

output "cluster_name" {
  value = aws_eks_cluster.main.name
}

output "admin_instance_id" {
  description = "Reach the private EKS API and RDS from here: aws ssm start-session --target <id>"
  value       = aws_instance.admin.id
}

output "app_ecr_repository_url" {
  description = "Where deploy-app.sh pushes the image of the account app."
  value       = aws_ecr_repository.app.repository_url
}

output "ecr_repository_url" {
  value = aws_ecr_repository.fusionauth.repository_url
}

output "api_key_secret_arn" {
  description = "The key that encrypts each instance's API key. The setting provisioning.apiKey.secretARN."
  value       = aws_secretsmanager_secret.api_key_encryption.arn
}

output "license_secret_arn" {
  description = "The FusionAuth license key of the instances. The setting provisioning.license.secretARN."
  value       = aws_secretsmanager_secret.license_key.arn
}

output "db_endpoint" {
  value = aws_db_instance.main.endpoint
}

output "db_admin_secret_arn" {
  value = aws_db_instance.main.master_user_secret[0].secret_arn
}
