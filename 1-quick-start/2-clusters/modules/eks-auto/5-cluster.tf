# EKS Cluster
resource "aws_eks_cluster" "main" {
  name     = var.cluster_name
  version  = var.cluster_version
  role_arn = aws_iam_role.cluster.arn

  bootstrap_self_managed_addons = false

  access_config {
    authentication_mode = "API"
  }

  # Enable Auto Mode
  compute_config {
    enabled       = true
    node_pools    = ["general-purpose"]
    node_role_arn = aws_iam_role.node.arn
  }

  kubernetes_network_config {
    elastic_load_balancing {
      enabled = true
    }
  }

  storage_config {
    block_storage {
      enabled = true
    }
  }

  vpc_config {
    endpoint_private_access = true
    endpoint_public_access  = true
    public_access_cidrs     = ["0.0.0.0/0"]
    subnet_ids              = data.aws_subnets.default.ids
  }

  enabled_cluster_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]

  upgrade_policy {
    support_type = "STANDARD"
  }

  tags = merge(var.tags, {
    Name = var.cluster_name
    Type = "EKS Cluster"
  })

  depends_on = [
    aws_iam_role_policy_attachment.cluster_AmazonEKSClusterPolicy,
    aws_iam_role_policy_attachment.cluster_AmazonEKSComputePolicy,
    aws_iam_role_policy_attachment.cluster_AmazonEKSBlockStoragePolicy,
    aws_iam_role_policy_attachment.cluster_AmazonEKSLoadBalancingPolicy,
    aws_iam_role_policy_attachment.cluster_AmazonEKSNetworkingPolicy,
  ]
}

data "tls_certificate" "main" {
  url = aws_eks_cluster.main.identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "main" {
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.main.certificates[0].sha1_fingerprint]
  url             = aws_eks_cluster.main.identity[0].oidc[0].issuer
}

# EKS Addons
resource "aws_eks_addon" "coredns" {
  addon_name   = "coredns"
  cluster_name = var.cluster_name

  depends_on = [
    aws_eks_cluster.main
  ]
}

resource "aws_eks_addon" "kube_proxy" {
  addon_name   = "kube-proxy"
  cluster_name = var.cluster_name

  depends_on = [
    aws_eks_cluster.main
  ]
}

data "aws_iam_policy_document" "vpc_cni" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"

    condition {
      test     = "StringEquals"
      variable = "${replace(aws_iam_openid_connect_provider.main.url, "https://", "")}:sub"
      values   = ["system:serviceaccount:kube-system:aws-node"]
    }

    principals {
      identifiers = [aws_iam_openid_connect_provider.main.arn]
      type        = "Federated"
    }
  }
}

resource "aws_iam_role" "vpc_cni" {
  name               = "${var.cluster_name}-vpc-cni-role"
  assume_role_policy = data.aws_iam_policy_document.vpc_cni.json
}

resource "aws_iam_role_policy_attachment" "vpc_cni" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.vpc_cni.name
}

resource "aws_eks_addon" "vpc_cni" {
  addon_name               = "vpc-cni"
  cluster_name             = var.cluster_name
  service_account_role_arn = aws_iam_role.vpc_cni.arn

  depends_on = [
    aws_eks_cluster.main
  ]
}

data "aws_iam_policy_document" "aws_ebs_csi_driver" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"

    condition {
      test     = "StringEquals"
      variable = "${replace(aws_iam_openid_connect_provider.main.url, "https://", "")}:sub"
      values   = ["system:serviceaccount:kube-system:aws-ebs-csi-driver"]
    }

    principals {
      identifiers = [aws_iam_openid_connect_provider.main.arn]
      type        = "Federated"
    }
  }
}

resource "aws_iam_role" "aws_ebs_csi_driver" {
  name               = "${var.cluster_name}-aws-ebs-csi-driver-role"
  assume_role_policy = data.aws_iam_policy_document.aws_ebs_csi_driver.json
}

resource "aws_iam_role_policy_attachment" "aws_ebs_csi_driver" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
  role       = aws_iam_role.aws_ebs_csi_driver.name
}

resource "aws_eks_addon" "aws_ebs_csi_driver" {
  addon_name               = "aws-ebs-csi-driver"
  cluster_name             = var.cluster_name
  service_account_role_arn = aws_iam_role.aws_ebs_csi_driver.arn

  depends_on = [
    aws_eks_cluster.main
  ]
}

resource "aws_eks_addon" "eks_pod_identity_agent" {
  addon_name   = "eks-pod-identity-agent"
  cluster_name = var.cluster_name
}

data "aws_iam_policy_document" "load_balancer_controller" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    effect  = "Allow"

    condition {
      test     = "StringEquals"
      variable = "${replace(aws_iam_openid_connect_provider.main.url, "https://", "")}:sub"
      values   = ["system:serviceaccount:kube-system:aws-load-balancer-controller"]
    }

    principals {
      identifiers = [aws_iam_openid_connect_provider.main.arn]
      type        = "Federated"
    }
  }
}

resource "aws_iam_role" "load_balancer_controller" {
  name               = "${var.cluster_name}-load-balancer-controller-role"
  assume_role_policy = data.aws_iam_policy_document.load_balancer_controller.json
}

resource "aws_iam_role_policy_attachment" "load_balancer_controller" {
  policy_arn = aws_iam_policy.cluster_lb_controller_policy.arn
  role       = aws_iam_role.load_balancer_controller.name
}

# EKS Access Entry for Node Role
resource "aws_eks_access_entry" "node" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_role.node.arn
  type          = "EC2"

  depends_on = [
    aws_eks_cluster.main
  ]

  tags = merge(var.tags, {
    Name = "${var.cluster_name}-node-access-entry"
    Type = "EKS Access Entry"
  })
}

# Associate the AutoNodePolicy with the access entry
resource "aws_eks_access_policy_association" "node" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = aws_iam_role.node.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSAutoNodePolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [
    aws_eks_access_entry.node
  ]
}

data "aws_iam_role" "eks_admin_role" {
  name = "eks-admin-role"
}

resource "aws_eks_access_entry" "eks_admin_role" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = data.aws_iam_role.eks_admin_role.arn
  type          = "STANDARD"

  depends_on = [
    aws_eks_cluster.main
  ]

  tags = merge(var.tags, {
    Name = "eks-admin-access-entry"
    Type = "EKS Access Entry"
  })
}

# AmazonEKSAdminPolicy,AmazonEKSAdminViewPolicy, AmazonEKSClusterAdminPolicy
resource "aws_eks_access_policy_association" "eks_admin_role_admin" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = data.aws_iam_role.eks_admin_role.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [
    aws_eks_access_entry.node
  ]
}

resource "aws_eks_access_policy_association" "eks_admin_role_admin_view" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = data.aws_iam_role.eks_admin_role.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSAdminViewPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [
    aws_eks_access_entry.node
  ]
}

resource "aws_eks_access_policy_association" "eks_admin_role_cluster_admin" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = data.aws_iam_role.eks_admin_role.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [
    aws_eks_access_entry.eks_admin_role
  ]
}

resource "aws_eks_access_policy_association" "eks_admin_role_networking_cluster_policy" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = data.aws_iam_role.eks_admin_role.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSNetworkingClusterPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [
    aws_eks_access_entry.eks_admin_role
  ]
}

resource "aws_eks_access_policy_association" "eks_admin_role_networking_policy" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = data.aws_iam_role.eks_admin_role.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSNetworkingPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [
    aws_eks_access_entry.eks_admin_role
  ]
}
