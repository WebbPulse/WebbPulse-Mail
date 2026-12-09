module "mail_domain" {
  source  = "terraform.webbpulse.com/WebbPulse/platform-modules/aws//modules/ses-mail-domain"
  version = "2.49.0"

  providers = {
    aws         = aws
    aws.records = aws.dns
  }

  domain                 = local.domain
  zone_id                = var.route53_zone_id
  record_mode            = "dkim_only"
  configuration_set_name = aws_sesv2_configuration_set.this.configuration_set_name
  spf_includes           = ["_spf.google.com"]
  dmarc_rua_addresses    = ["tyler@${local.domain}"]
  apex_mx_enabled        = false
}
