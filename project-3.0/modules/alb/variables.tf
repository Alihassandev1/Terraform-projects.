variable "project_name" {
  description = "Project resource naming prefix"
  type        = string
  default     = "image"
}

variable "vpc_id" {
  description = "VPC ID where the ALB and target groups operate"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs across at least two AZs"
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "An ALB requires at least two public subnets."
  }
}

variable "alb_security_group_id" {
  description = "Existing ALB security group ID"
  type        = string
}

variable "frontend_port" {
  description = "Frontend container port"
  type        = number
  default     = 3000
}

variable "backend_port" {
  description = "Backend container port"
  type        = number
  default     = 3001
}

variable "frontend_health_check_path" {
  description = "Frontend health check endpoint"
  type        = string
  default     = "/"
}

variable "backend_health_check_path" {
  description = "Backend health check endpoint; change to a real unauthenticated health route if needed"
  type        = string
  default     = "/"
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS. Null means HTTP only."
  type        = string
  default     = null
}

variable "domain_name" {
  description = "Domain name associated with the ACM certificate"
  type        = string
  default     = null
}

variable "enable_deletion_protection" {
  description = "Protect ALB from accidental deletion"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
