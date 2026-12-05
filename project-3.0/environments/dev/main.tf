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
  alb_origin = module.lb.alb_origin
}

module "lb" {
  source = "../../modules/lb"

  project_name = "image"

  vpc_id                    = module.network.vpc_id
  public_subnet_ids         = module.network.public_subnet_ids
  alb_security_group_id     = module.network.alb_security_group_id
  frontend_target_group_arn = module.lb.frontend_target_group_arn
  backend_target_group_arn  = module.lb.backend_target_group_arn

  frontend_port = 3000
  backend_port  = 3001
  backend_health_check_path = "/api/health"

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

  frontend_image        = var.frontend_image
  backend_image         = var.backend_image
  private_subnet_ids    = module.network.private_subnet_ids
  app_security_group_id = module.network.app_security_group_id

  frontend_target_group_arn = module.lb.frontend_target_group_arn
  backend_target_group_arn  = module.lb.backend_target_group_arn

  cors_origin = module.lb.alb_origin

  s3_bucket_arn  = module.storage.s3_bucket_arn
  s3_bucket_name = module.storage.s3_bucket_name

  db_master_secret_arn = module.db.master_user_secret_arn
  db_host              = module.db.endpoint
  db_port              = module.db.port
  db_name              = module.db.database_name

  depends_on = [module.db]
}

module "lambda" {
  source = "../../modules/lambda"

  lambda_image     = var.lambda_image
  image_bucket_arn = module.storage.s3_bucket_arn
  bucket_name      = module.storage.s3_bucket_name
  backend_url      = module.lb.backend_api_url
  depends_on       = [module.db]
}