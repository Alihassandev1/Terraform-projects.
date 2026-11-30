
variable "project_name" {
  description = "Name prefix for RDS resources."
  type        = string
  default     = "image"
}

variable "vpc_id" {
  description = "VPC ID where RDS will be deployed."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs across at least two AZs."
  type        = list(string)

  validation {
    condition     = length(distinct(var.private_subnet_ids)) >= 2
    error_message = "At least two distinct private subnet IDs are required."
  }
}

variable "app_security_group_id" {
  description = "Security group ID of the application."
  type        = string
}

variable "db_name" {
  description = "Initial PostgreSQL database name."
  type        = string
  default     = "imagedb"

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9_]{0,62}$", var.db_name))
    error_message = "Invalid PostgreSQL database name."
  }
}

variable "master_username" {
  description = "RDS master username."
  type        = string
  default     = "imageadmin"

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9_]{0,15}$", var.master_username))
    error_message = "Username must start with a letter and contain at most 16 valid characters."
  }
}

variable "engine_version" {
  description = "PostgreSQL engine version supported in the selected AWS region."
  type        = string
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Initial allocated storage in GB."
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Maximum autoscaled storage in GB."
  type        = number
  default     = 100
}

variable "backup_retention_period" {
  description = "Automated backup retention in days."
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Enable deletion protection."
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot when destroying the DB. Dev only."
  type        = bool
  default     = true
}
