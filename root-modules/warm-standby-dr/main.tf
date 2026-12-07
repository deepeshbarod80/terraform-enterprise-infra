# 1. Network Module
module "network" {
  source   = "../../modules/network"
  env      = local.env
  vpc_cidr = local.current_env.vpc_cidr
  tags     = local.current_env.tags
}

# 2. EKS Module
module "eks" {
  source           = "../../modules/eks"
  env              = local.env
  vpc_id           = module.network.vpc_id
  subnet_ids       = module.network.private_subnet_ids
  node_instance_type = local.current_env.eks_node_size
  node_min_size    = local.current_env.eks_node_min
  node_max_size    = local.current_env.eks_node_max
  tags             = local.current_env.tags
}

# 3. RDS Module
module "rds" {
  source          = "../../modules/rds"
  env             = local.env
  instance_class  = local.current_env.db_instance
  vpc_id          = module.network.vpc_id
  subnet_ids      = module.network.private_subnet_ids
  tags            = local.current_env.tags
}

# 4. Security Module (Example of extensibility)
module "security" {
  source = "../../modules/security"
  env    = local.env
  vpc_id = module.network.vpc_id
  tags   = local.current_env.tags
}
