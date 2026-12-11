variable "repository_name" {
  type = string
}

data "aws_ecr_repository" "shopflow" {
  name = var.repository_name
}
