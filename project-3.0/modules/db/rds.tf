
# Identify private subnets and their Availability Zones.
data "aws_subnet" "private" {
  for_each = toset(var.private_subnet_ids)

  id = each.value
}

# RDS must use private subnets across two AZs.
resource "aws_db_subnet_group" "this" {
  name        = "${var.project_name}-db-subnet-group"
  description = "Private subnet group for ${var.project_name} PostgreSQL"
  subnet_ids  = var.private_subnet_ids

  tags = {
    Name        = "${var.project_name}-db-subnet-group"
    Environment = "dev"
    Project     = var.project_name
  }

  lifecycle {
    precondition {
      condition = length(toset([
        for subnet in values(data.aws_subnet.private) :
        subnet.availability_zone
      ])) >= 2

      error_message = "RDS private subnets must span at least two Availability Zones."
    }
  }
}

# Database security group.
resource "aws_security_group" "db" {
  name        = "${var.project_name}-rds-sg"
  description = "Allow PostgreSQL traffic only from application SG"
  vpc_id      = var.vpc_id

  ingress {
    description     = "PostgreSQL from application"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [var.app_security_group_id]
  }

  # RDS does not need unrestricted outbound access.
  egress = []

  tags = {
    Name        = "${var.project_name}-rds-sg"
    Environment = "dev"
    Project     = var.project_name
  }
}

# PostgreSQL RDS instance.
resource "aws_db_instance" "this" {
  identifier = "${var.project_name}-postgres"

  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class

  db_name  = var.db_name
  username = var.master_username

  # AWS manages the master password in Secrets Manager.
  manage_master_user_password = true

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db.id]

  port              = 5432
  publicly_accessible = false

  multi_az = false

  backup_retention_period = var.backup_retention_period
  copy_tags_to_snapshot   = true

  auto_minor_version_upgrade = true
  apply_immediately          = true

  deletion_protection = var.deletion_protection
  skip_final_snapshot = var.skip_final_snapshot

  tags = {
    Name        = "${var.project_name}-postgres"
    Environment = "dev"
    Project     = var.project_name
  }
}
