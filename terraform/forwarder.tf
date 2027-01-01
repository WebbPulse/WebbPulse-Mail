module "forwarder" {
  source  = "terraform.webbpulse.com/WebbPulse/platform-modules/aws//modules/ses-forwarder"
  version = "2.110.0"

  name                   = local.name
  mail_bucket_name       = aws_s3_bucket.inbound.id
  mail_object_prefix     = local.inbound_object_prefix
  from_address           = local.forwarder_from_address
  from_label             = "webbpulse"
  sending_identity       = module.mail_domain.identity_name
  default_destinations   = var.forward_to
  configuration_set_name = aws_sesv2_configuration_set.this.configuration_set_name
  receipt_rule_arn       = local.inbound_rule_arn
  trusted_sender_domains = var.trusted_sender_domains
  store_only_addresses   = sort([for inbox in local.test_inboxes : inbox.address])
}
