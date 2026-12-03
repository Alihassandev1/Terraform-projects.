variable "project_name" {
  description = "Prefix used for Lambda and IAM resource names"
  type        = string
  default     = "image"
}

variable "lambda_image" {
  description = "Full ECR image URI, preferably pinned to an immutable image tag or digest"
  type        = string
}

variable "architecture" {
  description = "Lambda CPU architecture; the repository Dockerfile currently builds linux/amd64"
  type        = string
  default     = "x86_64"

  validation {
    condition     = contains(["x86_64", "arm64"], var.architecture)
    error_message = "architecture must be x86_64 or arm64."
  }
}

variable "image_bucket_arn" {
  description = "ARN of the private S3 bucket containing uploads/ and processed/"
  type        = string
}

variable "backend_url" {
  description = "Public ALB origin reachable by Lambda; the backend listener must route /internal/* to the backend"
  type        = string

  validation {
    condition     = can(regex("^https?://", var.backend_url))
    error_message = "backend_url must start with http:// or https://."
  }
}

variable "lambda_api_key" {
  description = "Shared callback API key expected by the backend"
  type        = string
  sensitive   = true
}

variable "memory_size" {
  description = "Lambda memory in MB; Sharp image processing benefits from additional memory"
  type        = number
  default     = 1024
}

variable "timeout" {
  description = "Maximum invocation duration in seconds"
  type        = number
  default     = 60
}

variable "max_width" {
  description = "Maximum output image width configured in the Lambda application"
  type        = number
  default     = 2000
}

variable "jpeg_quality" {
  description = "JPEG output quality from 1 to 100"
  type        = number
  default     = 80

  validation {
    condition     = var.jpeg_quality >= 1 && var.jpeg_quality <= 100
    error_message = "jpeg_quality must be between 1 and 100."
  }
}

variable "log_retention_days" {
  description = "CloudWatch Logs retention period"
  type        = number
  default     = 7
}

variable "tags" {
  description = "Tags applied to supported Lambda resources"
  type        = map(string)
  default     = {}
}