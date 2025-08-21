terraform {
  backend "local" {
    path = "./terraform.tfstate"
  }
}

module "cluster" {
  source = "../modules/eks-auto"

  cluster_name = "infra"

  create_logs_bucket = true
}
