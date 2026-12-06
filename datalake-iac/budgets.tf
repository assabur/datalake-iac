resource "aws_budgets_budget" "datalake" {
  name         = "${local.bucket_name}-monthly"
  budget_type  = "COST"
  limit_amount = tostring(var.budget_limit_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"
  tags         = local.datalake_tags

  # Le tag DataLake doit être activé comme tag de répartition des coûts.
  cost_filter {
    name   = "TagKeyValue"
    values = [format("user:DataLake$%s", local.bucket_name)]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.budget_alert_email]
  }
}
