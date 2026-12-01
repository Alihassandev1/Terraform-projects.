module "network" {
  source = "../../modules/network"
}

module "db" {
  source = "../../modules/db"
  db_security_group_id = module.network.db_security_group_id
  private_subnet_ids = module.network.private_subnet_ids
}

module "storage" {
  source = "../../modules/storage"
}

module "compute" {
  source = "../../modules/compute"
  frontend_image = var.frontend_image
  backend_image = var.backend_image
  s3_bucket_arn = module.storage.s3_bucket_arn
  s3_bucket_name = module.storage.s3_bucket_name
  private_subnet_ids = module.network.private_subnet_ids
  app_security_group_id = module.network.app_security_group_id
  frontend_target_group_arn = ""
  backend_target_group_arn = ""
  cors_origin = ""
  db_url_secret_arn = ""
}