resource "aws_cloudwatch_log_group" "app-api" {
  name              = format("/aws/api-gateway/%s/%s", var.project_name, var.environment)
  retention_in_days = 1
}