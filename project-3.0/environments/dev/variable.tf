variable "frontend_image" {
  description = "Frontend ECR image URI"
  type        = string
}

variable "backend_image" {
  description = "Backend ECR image URI"
  type        = string
}

variable "db_url_secret_arn" {
  description = "Secrets Manager ARN containing the full database connection URL"
  type        = string
}

variable "alb_certificate_arn" {
  description = "Validated ACM certificate ARN; null for HTTP-only dev"
  type        = string
  default     = null
}

variable "alb_domain_name" {
  description = "Domain name covered by the ACM certificate"
  type        = string
  default     = null
}
