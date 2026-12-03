variable "frontend_image" {
  description = "Frontend ECR image URI"
  type        = string
}

variable "backend_image" {
  description = "Backend ECR image URI"
  type        = string
}

variable "lambda_image" {
  description = "Lambda ECR image URI"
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
