resource "aws_sns_topic" "alerts" {
  name = "${local.bucket_name}-alerts"
  tags = local.datalake_tags
}

# L'abonnement devient actif après confirmation par email.
resource "aws_sns_topic_subscription" "alerts_email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.budget_alert_email
}

data "aws_iam_policy_document" "cloudwatch_publish" {
  statement {
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.alerts.arn]

    principals {
      type        = "Service"
      identifiers = ["cloudwatch.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_cloudwatch_metric_alarm.bucket_size.arn]
    }
  }
}

resource "aws_sns_topic_policy" "cloudwatch_publish" {
  arn    = aws_sns_topic.alerts.arn
  policy = data.aws_iam_policy_document.cloudwatch_publish.json
}
