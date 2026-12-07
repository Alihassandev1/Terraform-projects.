output "alb_dns_name" {
  description = "Public ALB DNS name"
  value       = "http://${module.lb.alb_dns_name}"
}