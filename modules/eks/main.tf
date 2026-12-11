module "eks" {
  #checkov:skip=CKV_TF_1:Registry module with version pinning (~> 21.0) satisfies supply chain integrity; commit-hash pinning only applies to git-source modules
  #checkov:skip=CKV_TF_2:Registry version pinning (~> 21.0) satisfies supply chain integrity
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = "${var.env}-eks"
  kubernetes_version = var.cluster_version

  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids

  enable_irsa                              = true
  enable_cluster_creator_admin_permissions = true

  endpoint_private_access      = true
  endpoint_public_access       = var.cluster_endpoint_public_access
  endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs

  enabled_log_types                      = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
  create_cloudwatch_log_group            = true
  cloudwatch_log_group_retention_in_days = var.log_retention_days

  addons = {
    coredns = {
      most_recent = true
    }
    kube-proxy = {
      most_recent = true
    }
    vpc-cni = {
      most_recent    = true
      before_compute = true
    }
  }

  eks_managed_node_groups = {
    default = {
      name           = "${var.env}-default"
      instance_types = var.node_instance_types
      capacity_type  = "ON_DEMAND"
      min_size       = var.node_min_size
      desired_size   = var.node_desired_size
      max_size       = var.node_max_size
      disk_size      = var.node_disk_size

      update_config = {
        max_unavailable_percentage = 33
      }

      tags = var.tags
    }
  }

  tags = var.tags
}
