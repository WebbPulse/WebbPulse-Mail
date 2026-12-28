locals {
  product_domains = {
    "carmodpicker.com" = {
      account_id    = "734702670403"
      zone_id       = "Z03899387GZ4WUAWPP7H"
      dns_role_name = "WebbPulse-Mail-Route53-CarModPicker"
    }
    "flagvane.dev" = {
      account_id    = "747730630105"
      zone_id       = "Z017559213X77H879LBBD"
      dns_role_name = "WebbPulse-Mail-Route53-Flagvane"
    }
  }

  product_dns_role_arns = {
    for domain, product in local.product_domains :
    domain => "arn:aws:iam::${product.account_id}:role/${product.dns_role_name}${var.webbpulse_run_phase == "plan" ? "-Reader" : ""}"
  }

  parent_verified_domains = ["terraform.${local.domain}"]
  receiving_domains       = concat([local.domain], local.parent_verified_domains, sort(keys(local.product_domains)))
  inbound_smtp_host       = "inbound-smtp.${var.aws_region}.amazonaws.com"
}

resource "aws_sesv2_email_identity" "product" {
  for_each = local.product_domains

  email_identity = each.key
}

module "carmodpicker_mail_records" {
  source = "./modules/product-mail-records"

  providers = {
    aws = aws.carmodpicker_dns
  }

  domain            = "carmodpicker.com"
  zone_id           = local.product_domains["carmodpicker.com"].zone_id
  dkim_tokens       = aws_sesv2_email_identity.product["carmodpicker.com"].dkim_signing_attributes[0].tokens
  inbound_smtp_host = local.inbound_smtp_host

  depends_on = [aws_ses_receipt_rule.inbound]
}

module "flagvane_mail_records" {
  source = "./modules/product-mail-records"

  providers = {
    aws = aws.flagvane_dns
  }

  domain            = "flagvane.dev"
  zone_id           = local.product_domains["flagvane.dev"].zone_id
  dkim_tokens       = aws_sesv2_email_identity.product["flagvane.dev"].dkim_signing_attributes[0].tokens
  inbound_smtp_host = local.inbound_smtp_host

  depends_on = [aws_ses_receipt_rule.inbound]
}
