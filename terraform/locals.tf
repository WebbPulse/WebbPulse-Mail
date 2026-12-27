locals {
  domain     = "webbpulse.com"
  name       = "webbpulse-mail"
  account_id = data.aws_caller_identity.current.account_id

  rule_set_name     = local.name
  inbound_rule_name = "${local.name}-inbound"
  inbound_rule_arn  = "arn:aws:ses:${var.aws_region}:${local.account_id}:receipt-rule-set/${local.rule_set_name}:receipt-rule/${local.inbound_rule_name}"

  inbound_bucket_name   = "${local.name}-inbound-${local.account_id}"
  inbound_object_prefix = "inbound/"

  test_inbox_object_prefix = "test-inbox/"
  test_inboxes = {
    for key, inbox in var.test_inboxes : key => {
      address               = "${key}@${local.domain}"
      object_prefix         = "${local.test_inbox_object_prefix}${key}/"
      rule_name             = "${local.name}-test-inbox-${key}"
      reader_principal_arns = inbox.reader_principal_arns
      reader_account_ids    = distinct([for arn in inbox.reader_principal_arns : split(":", arn)[4]])
    }
  }

  forwarder_from_address = "forwarder@${local.domain}"
  smtp_from_pattern      = "*@${local.domain}"

  common_tags = {
    Project     = "mail"
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
