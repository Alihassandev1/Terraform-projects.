
output "ecs_cluster_id" {
  value = aws_ecs_cluster.image.id
}

output "ecs_cluster_name" {
  value = aws_ecs_cluster.image.name
}

output "backend_service_name" {
  value = aws_ecs_service.backend.name
}

output "frontend_service_name" {
  value = aws_ecs_service.frontend.name
}

output "backend_task_definition_arn" {
  value = aws_ecs_task_definition.backend.arn
}

output "frontend_task_definition_arn" {
  value = aws_ecs_task_definition.frontend.arn
}

output "ecs_execution_role_arn" {
  value = aws_iam_role.task_execution.arn
}

output "backend_task_role_arn" {
  value = aws_iam_role.task.arn
}

output "lambda_api_url" {
  value = data.aws_secretsmanager_secret.lambda_api_key
}
