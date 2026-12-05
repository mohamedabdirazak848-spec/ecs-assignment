module "vpc" {
  source = "./modules/vpc"
  name   = var.project
}

module "acm" {
  source      = "./modules/acm"
  domain_name = "tm.${var.domain_name}"
  zone_id     = data.aws_route53_zone.this.zone_id
}

module "alb" {
  source            = "./modules/alb"
  name              = var.project
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  certificate_arn   = module.acm.certificate_arn
}

module "ecs" {
  source                = "./modules/ecs"
  name                  = var.project
  region                = var.region
  vpc_id                = module.vpc.vpc_id
  public_subnet_ids     = module.vpc.public_subnet_ids
  alb_security_group_id = module.alb.security_group_id
  target_group_arn      = module.alb.target_group_arn
  image                 = "${data.aws_ecr_repository.this.repository_url}:${var.image_tag}"

  depends_on = [module.alb]
}

resource "aws_route53_record" "tm" {
  zone_id = data.aws_route53_zone.this.zone_id
  name    = "tm.${var.domain_name}"
  type    = "A"

  alias {
    name                   = module.alb.dns_name
    zone_id                = module.alb.zone_id
    evaluate_target_health = true
  }
}