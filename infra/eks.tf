module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 18.0"
  cluster_name    = "my-cluster"
  cluster_version = "1.30"

  cluster_endpoint_public_access  = true

  eks_managed_node_group_defaults = {
    metadata_options = {
      http_tokens   = "optional"  # Allows fallback to IMDSv1
      http_endpoint = "enabled"   # Enable metadata service
    }
  }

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

  subnet_ids = module.vpc.private_subnets
  vpc_id     = module.vpc.vpc_id

  eks_managed_node_groups = {
    my-node-group = {
      min_size     = 1
      max_size     = 10
      desired_size = 1

      instance_types = ["t2.small"]
      capacity_type  = "ON_DEMAND"
    }
  }

  node_security_group_additional_rules = {
    outbound_egress_all = {
      description = "Allow egress traffic"
      type        = "egress"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }
}

# Attach the AmazonEC2FullAccess policy to the worker node IAM role created by the EKS module
resource "aws_iam_role_policy_attachment" "worker_node_ec2_full_access" {
  for_each = module.eks.eks_managed_node_groups

  # Extract the valid role name from the IAM Role ARN
  role = split("/", each.value["iam_role_arn"])[1]

  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}