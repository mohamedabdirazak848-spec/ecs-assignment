data "aws_route53_zone" "this" {
  name         = var.domain_name
  private_zone = false
}

data "aws_ecr_repository" "this" {
  name = var.project
}