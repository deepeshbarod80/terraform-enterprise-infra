resource "aws_cloudwatch_log_group" "application" {
  name              = "/platform/${var.env}/application"
  retention_in_days = var.log_retention_days
  tags              = var.tags
}

resource "aws_cloudwatch_metric_alarm" "node_cpu_high" {
  count = var.enable_container_insights_alarm ? 1 : 0

  alarm_name          = "${var.env}-eks-node-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "node_cpu_utilization"
  namespace           = "ContainerInsights"
  period              = 300
  statistic           = "Average"
  threshold           = var.alarm_threshold
  alarm_description   = "Average EKS node CPU utilization is above the configured threshold."
  treat_missing_data  = "notBreaching"
  dimensions          = { ClusterName = var.cluster_name }
  alarm_actions       = var.alarm_actions
  ok_actions          = var.alarm_actions
  tags                = var.tags
}
