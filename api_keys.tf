resource "aws_api_gateway_api_key" "jj" {
  name    = "Josimar Junior"
  enabled = true
}

resource "aws_api_gateway_usage_plan" "jj" {
  name = "App-API: JJ Usage Plan"

  throttle_settings {
    burst_limit = 10
    rate_limit  = 1
  }

  quota_settings {
    limit  = 10000
    period = "MONTH"
  }

  api_stages {
    api_id = aws_api_gateway_rest_api.app_api.id
    stage  = aws_api_gateway_stage.app_api.stage_name
  }
}

resource "aws_api_gateway_usage_plan_key" "jj" {
  key_id        = aws_api_gateway_api_key.jj.id
  usage_plan_id = aws_api_gateway_usage_plan.jj.id
  key_type      = "API_KEY"
}