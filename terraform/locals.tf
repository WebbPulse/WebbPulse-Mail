locals {
  domain     = "webbpulse.com"
  name       = "webbpulse-mail"
  account_id = data.aws_caller_identity.current.account_id

  inbound_recipients = concat([local.domain], [for label in var.inbound_test_subdomains : "${label}.${local.domain}"])

  rule_set_name     = local.name
  inbound_rule_name = "${local.name}-inbound"
  inbound_rule_arn  = "arn:aws:ses:${var.aws_region}:${local.account_id}:receipt-rule-set/${local.rule_set_name}:receipt-rule/${local.inbound_rule_name}"

  inbound_bucket_name   = "${local.name}-inbound-${local.account_id}"
  inbound_object_prefix = "inbound/"

  forwarder_from_address = "forwarder@${local.domain}"
  smtp_from_pattern      = "*@${local.domain}"

  common_tags = {
    Project     = "mail"
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
