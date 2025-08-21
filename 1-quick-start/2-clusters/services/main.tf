terraform {
  backend "local" {
    path = "./terraform.tfstate"
  }
}

module "cluster" {
  source = "../modules/eks-auto"

  cluster_name = "services"

  create_ecr_repositories = true
  ecr_repositories        = ["golang", "python", "nodejs"]
}
