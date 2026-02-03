resource "aws_api_gateway_rest_api" "app_api" {
  name = format("%s-%s", var.project_name, var.environment)

  description = "API for app_api"

  body = file("${path.module}/environment/${var.environment}/openapi.json")

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

resource "aws_api_gateway_deployment" "app_api" {
  rest_api_id = aws_api_gateway_rest_api.app_api.id

  triggers = {
    redeploy = sha256(jsonencode(aws_api_gateway_rest_api.app_api.body))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "app_api" {
  deployment_id = aws_api_gateway_deployment.app_api.id
  rest_api_id   = aws_api_gateway_rest_api.app_api.id
  stage_name    = var.environment

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.app-api.arn

    format = jsonencode({
      requestId         = "$context.requestId",
      ip                = "$context.identity.sourceIp",
      caller            = "$context.identity.caller",
      user              = "$context.identity.user",
      requestTime       = "$context.requestTime",
      httpMethod        = "$context.httpMethod",
      resourcePath      = "$context.resourcePath",
      status            = "$context.status",
      protocol          = "$context.protocol",
      responseLength    = "$context.responseLength",
      responseTime      = "$context.responseLatency",
      responseBody      = "$context.responseBody",
      integrationStatus = "$context.integrationStatus",
      errorMessage      = "$context.error.message",
      errorType         = "$context.error.responseType"
    })
  }

  variables = {
    vpcLinkId = data.aws_ssm_parameter.vpc_link.value
  }
}

resource "aws_api_gateway_method_settings" "app_api" {
  rest_api_id = aws_api_gateway_rest_api.app_api.id
  stage_name  = aws_api_gateway_stage.app_api.stage_name

  method_path = "*/*"

  settings {
    throttling_rate_limit  = 10
    throttling_burst_limit = 10

    logging_level = "INFO"

    metrics_enabled    = true
    data_trace_enabled = true
  }
}