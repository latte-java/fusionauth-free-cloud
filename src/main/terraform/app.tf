# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Section 7 of the architecture document: what the account app needs to create instances.
# The app's own Deployment is not created here. It must run in the cluster as the service account named below,
# which EKS Pod Identity gives this role.

variable "app_namespace" {
  description = "Namespace that the account app runs in."
  default     = "account-app"
}

variable "app_service_account" {
  description = "Service account that the account app runs as."
  default     = "account-app"
}

resource "aws_iam_role" "app" {
  name               = "${local.name}-account-app"
  assume_role_policy = local.assume["pods.eks"]
}

# The key that encrypts the API key of each instance in the account database: 32 random bytes, as Base64. If it is
# lost or replaced, the app can no longer use the API keys it has stored, and so can no longer repair an instance's
# login or change its admins.
resource "random_bytes" "api_key_encryption" {
  length = 32
}

resource "aws_secretsmanager_secret" "api_key_encryption" {
  name       = "${local.name}/api-key-encryption"
  kms_key_id = aws_kms_key.main.arn
}

resource "aws_secretsmanager_secret_version" "api_key_encryption" {
  secret_id     = aws_secretsmanager_secret.api_key_encryption.id
  secret_string = random_bytes.api_key_encryption.base64
}

# The FusionAuth license key that every new instance gets from its kickstart file. Only the secret is made here, so
# that the key is in neither the repository nor the state. Set its value by hand:
#
#   aws secretsmanager put-secret-value --secret-id fafc/license-key --secret-string <key>
#
# Until it has a value, instances are created without a license.
resource "aws_secretsmanager_secret" "license_key" {
  name       = "${local.name}/license-key"
  kms_key_id = aws_kms_key.main.arn
}

resource "aws_iam_role_policy" "app" {
  role = aws_iam_role.app.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { # The RDS admin login, to create each instance's database and role.
        Effect   = "Allow"
        Action   = "secretsmanager:GetSecretValue"
        Resource = aws_db_instance.main.master_user_secret[0].secret_arn
      },
      { # The key that encrypts each instance's API key.
        Effect   = "Allow"
        Action   = "secretsmanager:GetSecretValue"
        Resource = aws_secretsmanager_secret.api_key_encryption.arn
      },
      { # The FusionAuth license key of the instances.
        Effect   = "Allow"
        Action   = "secretsmanager:GetSecretValue"
        Resource = aws_secretsmanager_secret.license_key.arn
      },
      {
        Effect    = "Allow"
        Action    = "kms:Decrypt"
        Resource  = aws_kms_key.main.arn
        Condition = { StringEquals = { "kms:ViaService" = "secretsmanager.${var.region}.amazonaws.com" } }
      },
      { # One distribution tenant per instance. A tenant is turned off before it is deleted.
        Effect = "Allow"
        Action = [
          "cloudfront:CreateDistributionTenant",
          "cloudfront:DeleteDistributionTenant",
          "cloudfront:GetDistributionTenant",
          "cloudfront:GetDistributionTenantByDomain",
          "cloudfront:UpdateDistributionTenant",
        ]
        Resource = "*"
      },
      { # The cloud id record of each instance. Nothing but CNAME records.
        Effect    = "Allow"
        Action    = "route53:ChangeResourceRecordSets"
        Resource  = aws_route53_zone.main.arn
        Condition = { "ForAllValues:StringEquals" = { "route53:ChangeResourceRecordSetsRecordTypes" = ["CNAME"] } }
      },
      { # A record is looked for before it is created, and deleting one needs the record as Route 53 holds it.
        Effect   = "Allow"
        Action   = "route53:ListResourceRecordSets"
        Resource = aws_route53_zone.main.arn
      },
      {
        Effect   = "Allow"
        Action   = "route53:GetChange"
        Resource = "arn:aws:route53:::change/*"
      },
    ]
  })
}

resource "aws_eks_pod_identity_association" "app" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = var.app_namespace
  service_account = var.app_service_account
  role_arn        = aws_iam_role.app.arn
}

# The app creates a namespace per instance, which only a cluster-wide permission allows.
resource "aws_eks_access_entry" "app" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_role.app.arn
}

resource "aws_eks_access_policy_association" "app" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_eks_access_entry.app.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}

# People who run the account app on their own machine, through SSM tunnels on the admin instance. The app then logs in
# to the cluster as their own IAM role. Pass the roles on the command line, because they belong to one AWS account:
#   tofu apply -var 'developer_role_arns=["arn:aws:iam::<account>:role/<path>/<name>"]'

variable "developer_role_arns" {
  description = "IAM roles, with their path, that get cluster admin access to run the account app locally."
  type        = list(string)
  default     = []
}

resource "aws_eks_access_entry" "developer" {
  for_each      = toset(var.developer_role_arns)
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = each.value
}

resource "aws_eks_access_policy_association" "developer" {
  for_each      = aws_eks_access_entry.developer
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = each.value.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}

# The values of the account app's provisioning settings. See the README.

output "cluster_endpoint" {
  value = aws_eks_cluster.main.endpoint
}

output "cluster_certificate_authority" {
  value = aws_eks_cluster.main.certificate_authority[0].data
}

output "zone_id" {
  value = aws_route53_zone.main.zone_id
}
