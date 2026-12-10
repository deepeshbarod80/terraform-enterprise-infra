resource "aws_route53_health_check" "primary" {
  fqdn              = var.primary_health_check_fqdn
  port              = var.primary_health_check_port
  type              = var.primary_health_check_type
  resource_path     = var.primary_health_check_path
  request_interval  = 30
  failure_threshold = 3
  measure_latency   = true
  tags              = var.tags
}

resource "aws_route53_record" "primary" {
  zone_id        = var.zone_id
  name           = var.record_name
  type           = var.record_type
  ttl            = var.ttl
  records        = [var.primary_record_value]
  set_identifier = "primary"

  failover_routing_policy {
    type = "PRIMARY"
  }
  health_check_id = aws_route53_health_check.primary.id
}

resource "aws_route53_record" "secondary" {
  zone_id        = var.zone_id
  name           = var.record_name
  type           = var.record_type
  ttl            = var.ttl
  records        = [var.secondary_record_value]
  set_identifier = "secondary"

  failover_routing_policy {
    type = "SECONDARY"
  }
}
