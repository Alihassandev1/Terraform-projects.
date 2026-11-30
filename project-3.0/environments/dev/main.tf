module "network" {
  source = "../../modules/network"
}

module "db" {
  source = "../../modules/db"
  db_security_group_id = module.network.db_security_group_id
  vpc_id = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids 
}

module "storage" {
  source = "../../modules/storage"
}