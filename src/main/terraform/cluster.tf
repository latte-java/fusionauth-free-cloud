# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Section 5.1 of the architecture document: the internal ALB, EKS, ECR, and the admin host.
# Not created here, because they are installed inside the cluster: Envoy Gateway, AWS Load Balancer Controller,
# Cluster Autoscaler, and External Secrets Operator. Their IAM roles are created here.

# Internal ALB

resource "aws_lb" "main" {
  name            = local.name
  internal        = true
  subnets         = aws_subnet.app[*].id
  security_groups = [aws_security_group.alb.id]

  access_logs {
    bucket  = aws_s3_bucket.logs.id
    prefix  = "alb"
    enabled = true
  }

  depends_on = [aws_s3_bucket_policy.logs]
}

# The AWS Load Balancer Controller binds the gateway pod IPs to this group with a TargetGroupBinding.
resource "aws_lb_target_group" "gateway" {
  name        = "${local.name}-gateway"
  vpc_id      = aws_vpc.main.id
  target_type = "ip"
  protocol    = "HTTPS"
  port        = var.gateway_port

  # The gateway answers 404 for a host it does not know, which still shows it is up.
  health_check {
    protocol = "HTTPS"
    matcher  = "200-499"
  }
}

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.main.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = aws_acm_certificate_validation.origin.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.gateway.arn
  }
}

# EKS cluster

resource "aws_iam_role" "cluster" {
  name               = "${local.name}-cluster"
  assume_role_policy = local.assume["eks"]
}

resource "aws_iam_role_policy_attachment" "cluster" {
  role       = aws_iam_role.cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role_policy" "cluster_kms" {
  role = aws_iam_role.cluster.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["kms:Encrypt", "kms:Decrypt", "kms:DescribeKey", "kms:ListGrants"]
      Resource = aws_kms_key.main.arn
    }]
  })
}

resource "aws_eks_cluster" "main" {
  name     = local.name
  role_arn = aws_iam_role.cluster.arn

  access_config {
    authentication_mode = "API"
  }

  vpc_config {
    subnet_ids              = aws_subnet.app[*].id
    endpoint_private_access = true
    endpoint_public_access  = false
  }

  encryption_config {
    resources = ["secrets"]

    provider {
      key_arn = aws_kms_key.main.arn
    }
  }

  depends_on = [aws_iam_role_policy_attachment.cluster, aws_iam_role_policy.cluster_kms]
}

# Add-ons that must exist before the nodes start. The node count per pod depends on prefix delegation.
resource "aws_eks_addon" "node" {
  for_each = {
    eks-pod-identity-agent = null
    kube-proxy             = null
    vpc-cni = jsonencode({
      enableNetworkPolicy = "true"
      env                 = { ENABLE_PREFIX_DELEGATION = "true" }
    })
  }

  cluster_name                = aws_eks_cluster.main.name
  addon_name                  = each.key
  configuration_values        = each.value
  resolve_conflicts_on_create = "OVERWRITE"
}

resource "aws_eks_addon" "coredns" {
  cluster_name                = aws_eks_cluster.main.name
  addon_name                  = "coredns"
  resolve_conflicts_on_create = "OVERWRITE"
  depends_on                  = [aws_eks_node_group.main]
}

# Nodes. A managed node group, because project accounts deny ec2:CreateFleet, which Karpenter and EKS Auto Mode need.

resource "aws_iam_role" "node" {
  name               = "${local.name}-node"
  assume_role_policy = local.assume["ec2"]
}

resource "aws_iam_role_policy_attachment" "node" {
  for_each   = toset(["AmazonEKSWorkerNodePolicy", "AmazonEKS_CNI_Policy", "AmazonEC2ContainerRegistryPullOnly"])
  role       = aws_iam_role.node.name
  policy_arn = "arn:aws:iam::aws:policy/${each.key}"
}

# IMDSv2 with a hop limit of 1, so pods cannot read the node's credentials.
resource "aws_launch_template" "node" {
  name = "${local.name}-node"

  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }
}

resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "main"
  node_role_arn   = aws_iam_role.node.arn
  subnet_ids      = aws_subnet.app[*].id
  ami_type        = "AL2023_ARM_64_STANDARD"
  instance_types  = [var.node_instance_type]

  launch_template {
    id      = aws_launch_template.node.id
    version = aws_launch_template.node.latest_version
  }

  scaling_config {
    min_size     = 3
    desired_size = 3
    max_size     = var.node_max_count
  }

  # The Cluster Autoscaler changes the desired size.
  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }

  depends_on = [aws_eks_addon.node, aws_iam_role_policy_attachment.node]
}

# IAM roles for the controllers, given to their service accounts through EKS Pod Identity.
# Each key is the name of the controller's service account.

locals {
  controllers = {
    aws-load-balancer-controller = {
      namespace = "kube-system"
      statements = [
        { Effect = "Allow", Action = ["ec2:Describe*", "elasticloadbalancing:Describe*"], Resource = "*" },
        {
          Effect   = "Allow"
          Action   = ["elasticloadbalancing:RegisterTargets", "elasticloadbalancing:DeregisterTargets"]
          Resource = aws_lb_target_group.gateway.arn
        },
      ]
    }
    cluster-autoscaler = {
      namespace = "kube-system"
      statements = [
        { Effect = "Allow", Action = ["autoscaling:Describe*", "ec2:Describe*", "eks:DescribeNodegroup"], Resource = "*" },
        {
          Effect    = "Allow"
          Action    = ["autoscaling:SetDesiredCapacity", "autoscaling:TerminateInstanceInAutoScalingGroup"]
          Resource  = "*"
          Condition = { StringEquals = { "aws:ResourceTag/eks:cluster-name" = local.name } }
        },
      ]
    }
    external-secrets = {
      namespace = "external-secrets"
      statements = [{
        Effect   = "Allow"
        Action   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
        Resource = "arn:aws:secretsmanager:${var.region}:${local.account_id}:secret:${local.name}/*"
      }]
    }
  }
}

resource "aws_iam_role" "controller" {
  for_each           = local.controllers
  name               = "${local.name}-${each.key}"
  assume_role_policy = local.assume["pods.eks"]
}

resource "aws_iam_role_policy" "controller" {
  for_each = local.controllers
  role     = aws_iam_role.controller[each.key].name
  policy   = jsonencode({ Version = "2012-10-17", Statement = each.value.statements })
}

resource "aws_eks_pod_identity_association" "controller" {
  for_each        = local.controllers
  cluster_name    = aws_eks_cluster.main.name
  namespace       = each.value.namespace
  service_account = each.key
  role_arn        = aws_iam_role.controller[each.key].arn
}

# The FusionAuth image is mirrored here and pulled through the ECR endpoints.
resource "aws_ecr_repository" "fusionauth" {
  name = "fusionauth/fusionauth-app"
}

# The image of the account app. src/main/scripts/deploy-app.sh builds it and pushes it here.
resource "aws_ecr_repository" "app" {
  name = "fusionauth-free-cloud/account-app"
}

# Admin host. The EKS API is private, so kubectl runs here, through SSM Session Manager.
# It sits in the node security group, so it can also reach RDS.

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-arm64"
}

resource "aws_iam_role" "admin" {
  name               = "${local.name}-admin"
  assume_role_policy = local.assume["ec2"]
}

resource "aws_iam_role_policy_attachment" "admin" {
  role       = aws_iam_role.admin.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy" "admin" {
  role = aws_iam_role.admin.name

  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "eks:DescribeCluster", Resource = aws_eks_cluster.main.arn }]
  })
}

resource "aws_iam_instance_profile" "admin" {
  name = "${local.name}-admin"
  role = aws_iam_role.admin.name
}

resource "aws_instance" "admin" {
  ami                    = data.aws_ssm_parameter.al2023.insecure_value
  instance_type          = "t4g.small"
  subnet_id              = aws_subnet.app[0].id
  vpc_security_group_ids = [local.node_sg]
  iam_instance_profile   = aws_iam_instance_profile.admin.name
  tags                   = { Name = "${local.name}-admin" }

  metadata_options {
    http_tokens = "required"
  }

  lifecycle {
    ignore_changes = [ami]
  }
}

resource "aws_eks_access_entry" "admin" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_role.admin.arn
}

resource "aws_eks_access_policy_association" "admin" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_eks_access_entry.admin.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}
