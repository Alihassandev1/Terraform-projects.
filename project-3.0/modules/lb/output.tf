
output "alb_id" {
  description = "Application Load Balancer ID"
  value       = aws_lb.image.id
}

output "alb_arn" {
  description = "Application Load Balancer ARN"
  value       = aws_lb.image.arn
}

output "alb_dns_name" {
  description = "Public ALB DNS name"
  value       = aws_lb.image.dns_name
}

output "alb_zone_id" {
  description = "ALB hosted zone ID for Route53 alias records"
  value       = aws_lb.image.zone_id
}

output "alb_origin" {
  description = "Public application origin"
  value = (
    var.certificate_arn != null
    ? "https://${var.domain_name}"
    : "http://${aws_lb.image.dns_name}"
  )
}

output "backend_api_url" {
  description = "Public backend API URL"
  value       = "${local.alb_origin}/api"
}

output "frontend_target_group_arn" {
  description = "Frontend target group ARN"
  value       = aws_lb_target_group.frontend.arn
}

output "backend_target_group_arn" {
  description = "Backend target group ARN"
  value       = aws_lb_target_group.backend.arn
}
