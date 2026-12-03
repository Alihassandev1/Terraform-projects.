# ---------- General ----------
variable "project_name" {
  description = "Prefix used in the names of all resources"
  type        = string
  default     = "image"
}

# ---------- Networking (comes from the VPC module) ----------
variable "public_subnet_ids" {
  description = "Private subnets where the Fargate tasks run"
  type        = list(string)
}

variable "alb_security_group_id" {
  description = "Security group for the tasks (allows traffic only from the ALB)"
  type        = string
}

# ---------- Load balancer (comes from the ALB module) ----------
variable "backend_target_group_arn" {
  description = "ALB target group for the backend"
  type        = string
}

variable "frontend_target_group_arn" {
  description = "ALB target group for the frontend"
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "tags" {
  type = map(string)
  default = {}
}

variable "frontend_health_check_path" {
  default = "/"
}

variable "frontend_port" {
  default = 3000
}

variable "backend_port" {
  default = 3001
}

variable "backend_health_check_path" {
  default = "/"
}

variable "certificate_arn" {
  default = null
}

variable "domain_name" {
  default = null
}

variable "enable_deletion_protection" {
  default = false
}