resource "aws_api_gateway_rest_api" "app-api" {
  name = format("%s-%s", var.project_name, var.environment)

  description = "API for app-api"

  body = file("${path.module}/environment/${var.environment}/openapi.json")

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

resource "aws_api_gateway_deployment" "app-api" {
  rest_api_id = aws_api_gateway_rest_api.app-api.id

  triggers = {
    redeploy = sha256(jsonencode(aws_api_gateway_rest_api.app-api.body))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "app-api" {
  deployment_id = aws_api_gateway_deployment.app-api.id
  rest_api_id   = aws_api_gateway_rest_api.app-api.id
  stage_name    = var.environment

  variables = {
    vpcLinkId = data.aws_ssm_parameter.vpc_link.value
  }
}