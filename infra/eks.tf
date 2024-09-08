module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 18.0"
  cluster_name    = "my-cluster"
  cluster_version = "1.30"

  cluster_endpoint_public_access  = true

  cluster_addons = {
    coredns = {
      most_recent = true
    }
    kube-proxy = {
      most_recent = true
    }
    vpc-cni = {
      most_recent = true
    }
  }
  subnet_ids      = module.vpc.private_subnets
  vpc_id = module.vpc.vpc_id

  eks_managed_node_groups = {
    example = {
      min_size     = 1
      max_size     = 10
      desired_size = 1

      instance_types = ["t2.small"]
      capacity_type  = "ON_DEMAND"

    }
  }
  
# Attach EC2 Full Access to the IAM role created by the EKS module for worker nodes
resource "aws_iam_role_policy_attachment" "ec2_full_access_for_worker_nodes" {
  role       = module.eks.worker_iam_role_name # This refers to the IAM role created by the EKS module
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2FullAccess"
}

}

