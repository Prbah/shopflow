moved {
  from = module.eks.aws_eks_addon.ebs_csi
  to   = aws_eks_addon.ebs_csi
}

terraform {
  required_version = ">= 1.10.0"


  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket       = "shopflow-tfstate-390663897243-ap-southeast-2"
    key          = "shopflow/prod/terraform.tfstate"
    region       = "ap-southeast-2"
    use_lockfile = true
  }
}

provider "aws" {
  region = "ap-southeast-2"
}

module "vpc" {
  source = "../../modules/vpc"

  vpc_id       = "vpc-01f6f9e2069698c48"
  environment  = "production"
  project_name = "shopflow"

  public_subnet_cidrs = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]

  private_subnet_cidrs = [
    "10.0.11.0/24",
    "10.0.12.0/24"
  ]

  availability_zones = [
    "ap-southeast-2a",
    "ap-southeast-2b"
  ]

}

module "iam" {
  source = "../../modules/iam"

  project_name = "shopflow"
  environment  = "production"
}

module "ecr" {
  source          = "../../modules/ecr"
  repository_name = "shopflow-product"
}


module "eks" {
  source = "../../modules/eks"

  project_name = "shopflow"
  environment  = "production"

  eks_cluster_role_arn        = module.iam.eks_cluster_role_arn
  eks_node_role_arn           = module.iam.eks_node_role_arn
  cluster_public_access_cidrs = ["54.206.61.255/32"]
  alb_controller_role_arn     = module.iam.alb_controller_role_arn
  public_subnet_ids           = module.vpc.public_subnet_ids
  private_subnet_ids          = module.vpc.private_subnet_ids

  kubernetes_version = "1.37"

  node_instance_type = "c7i-flex.large"

  desired_size = 1
  min_size     = 1
  max_size     = 2

  depends_on = [
    module.iam
  ]
}


resource "aws_eks_pod_identity_association" "ebs_csi" {
  cluster_name    = module.eks.cluster_name
  namespace       = "kube-system"
  service_account = "ebs-csi-controller-sa"
  role_arn        = module.iam.ebs_csi_role_arn

  depends_on = [
    module.eks
  ]
}


resource "aws_eks_addon" "ebs_csi" {
  cluster_name = module.eks.cluster_name
  addon_name   = "aws-ebs-csi-driver"

  depends_on = [
    aws_eks_pod_identity_association.ebs_csi
  ]
}
