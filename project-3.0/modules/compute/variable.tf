# ---------- General ----------
variable "project_name" {
  description = "Prefix used in the names of all resources"
  type        = string
  default     = "image"
}

variable "aws_region" {
  description = "AWS region (used for logs and the AWS_REGION env var)"
  type        = string
  default = "us-east-1"
}

# ---------- Networking (comes from the VPC module) ----------
variable "private_subnet_ids" {
  description = "Private subnets where the Fargate tasks run"
  type        = list(string)
}

variable "app_security_group_id" {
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

# ---------- Images (ECR) ----------
variable "backend_image" {
  description = "Full backend image URI, e.g. 123456789012.dkr.ecr.us-east-1.amazonaws.com/image-backend:latest"
  type        = string
}

variable "frontend_image" {
  description = "Full frontend image URI"
  type        = string
}

# ---------- Container settings ----------
variable "backend_port" {
  description = "Port the backend listens on (NestJS, EXPOSE 3001)"
  type        = number
  default     = 3001
}

variable "frontend_port" {
  description = "Port the frontend listens on (Next.js, EXPOSE 3000)"
  type        = number
  default     = 3000
}

variable "task_cpu" {
  description = "Fargate CPU units per task (256 = 0.25 vCPU)"
  type        = number
  default     = 256
}

variable "task_memory" {
  description = "Fargate memory in MiB per task"
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "How many copies of each service to run"
  type        = number
  default     = 1
}

# ---------- App configuration ----------
variable "s3_bucket_name" {
  description = "Name of the image bucket"
  type        = string
}

variable "s3_bucket_arn" {
  description = "ARN of the image bucket (for the task role policy)"
  type        = string
}

variable "cors_origin" {
  description = "Frontend origin the backend should allow (CORS)"
  type        = string
}

# ---------- Secrets (Secrets Manager ARNs, plain-string secrets) ----------
variable "db_master_secret_arn" {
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

variable "db_host" {
  description = "RDS instance endpoint"
  type        = string
}

variable "db_port" {
  description = "RDS instance port"
  type        = number
}

variable "db_name" {
  description = "RDS database name"
  type        = string
}