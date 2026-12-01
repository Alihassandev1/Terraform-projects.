module "network" {
  source = "../../modules/network"
}

module "db" {
  source = "../../modules/db"

  db_security_group_id = module.network.db_security_group_id
  private_subnet_ids   = module.network.private_subnet_ids
}

module "storage" {
  source = "../../modules/storage"
}

module "alb" {
  source = "../../modules/alb"

  project_name = "image"

  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.network.alb_security_group_id

  frontend_port = 3000
  backend_port  = 3001

  certificate_arn = var.alb_certificate_arn
  domain_name     = var.alb_domain_name

  enable_deletion_protection = false

  tags = {
    Project     = "image-service"
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}

module "compute" {
  source = "../../modules/compute"

  project_name = "image"

  frontend_image = var.frontend_image
  backend_image  = var.backend_image

  private_subnet_ids   = module.network.private_subnet_ids
  app_security_group_id = module.network.app_security_group_id

  frontend_target_group_arn = module.alb.frontend_target_group_arn
  backend_target_group_arn  = module.alb.backend_target_group_arn

  cors_origin = module.alb.alb_origin

  s3_bucket_arn  = module.storage.s3_bucket_arn
  s3_bucket_name = module.storage.s3_bucket_name

  db_url_secret_arn = var.db_url_secret_arn

  depends_on = [module.alb]
}
