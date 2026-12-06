resource "aws_cloudwatch_metric_alarm" "bucket_size" {
  alarm_name          = "${local.bucket_name}-size"
  alarm_description   = "Alerte quand le stockage S3 Standard du Data Lake dépasse le seuil configuré."
  namespace           = "AWS/S3"
  metric_name         = "BucketSizeBytes"
  statistic           = "Average"
  period              = 86400
  evaluation_periods  = 1
  comparison_operator = "GreaterThanThreshold"
  threshold           = var.bucket_size_alarm_threshold_bytes
  alarm_actions       = [aws_sns_topic.alerts.arn]
  tags                = local.datalake_tags

  dimensions = {
    BucketName  = aws_s3_bucket.datalake.id
    StorageType = "StandardStorage"
  }
}
