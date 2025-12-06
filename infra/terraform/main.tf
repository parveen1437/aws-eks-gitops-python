module "vpc" {
  source = "./vpc"
}

module "iam" {
  source       = "./iam"
  cluster_name = var.cluster_name
}

module "eks" {
  source          = "./eks"
  cluster_name    = var.cluster_name
  vpc_id          = module.vpc.vpc_id
  private_subnets = module.vpc.private_subnets
  public_subnets  = module.vpc.public_subnets
  cluster_role_arn = module.iam.cluster_role_arn
  node_role_arn    = module.iam.node_role_arn
}
