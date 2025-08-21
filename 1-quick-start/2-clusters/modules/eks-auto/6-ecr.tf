resource "aws_ecr_repository" "repositories" {
  count = var.create_ecr_repositories ? length(var.ecr_repositories) : 0
  name  = var.ecr_repositories[count.index]

  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = merge(var.tags, {
    Name = var.ecr_repositories[count.index]
    Type = "ECR Repository"
  })
}

data "aws_secretsmanager_secret" "docker_credential" {
  count = var.create_ecr_repositories ? 1 : 0

  name = "ecr-pullthroughcache/docker-credential"
}

resource "aws_ecr_pull_through_cache_rule" "main" {
  count = var.create_ecr_repositories ? 1 : 0

  ecr_repository_prefix = "docker"
  upstream_registry_url = "registry-1.docker.io"
  credential_arn        = data.aws_secretsmanager_secret.docker_credential[0].arn
}
