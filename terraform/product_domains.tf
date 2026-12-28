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
    "watchlamp.dev" = {
      account_id    = "860922940110"
      zone_id       = "Z01462541UQK6J7SFITT6"
      dns_role_name = "WebbPulse-Mail-Route53-Watchlamp"
    }
    "waxtrail.dev" = {
      account_id    = "217411213310"
      zone_id       = "Z09119392KWZHXQM8H1D2"
      dns_role_name = "WebbPulse-Mail-Route53-Waxtrail"
    }
    "spanwake.dev" = {
      account_id    = "244525753875"
      zone_id       = "Z03984451EINX87ROMSEA"
      dns_role_name = "WebbPulse-Mail-Route53-Spanwake"
    }
    "standupless.dev" = {
      account_id    = "147741822161"
      zone_id       = "Z0959274HZA1YYG39XL2"
      dns_role_name = "WebbPulse-Mail-Route53-Standupless"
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

module "watchlamp_mail_records" {
  source = "./modules/product-mail-records"

  providers = {
    aws = aws.watchlamp_dns
  }

  domain            = "watchlamp.dev"
  zone_id           = local.product_domains["watchlamp.dev"].zone_id
  dkim_tokens       = aws_sesv2_email_identity.product["watchlamp.dev"].dkim_signing_attributes[0].tokens
  inbound_smtp_host = local.inbound_smtp_host

  depends_on = [aws_ses_receipt_rule.inbound]
}

module "waxtrail_mail_records" {
  source = "./modules/product-mail-records"

  providers = {
    aws = aws.waxtrail_dns
  }

  domain            = "waxtrail.dev"
  zone_id           = local.product_domains["waxtrail.dev"].zone_id
  dkim_tokens       = aws_sesv2_email_identity.product["waxtrail.dev"].dkim_signing_attributes[0].tokens
  inbound_smtp_host = local.inbound_smtp_host

  depends_on = [aws_ses_receipt_rule.inbound]
}

module "spanwake_mail_records" {
  source = "./modules/product-mail-records"

  providers = {
    aws = aws.spanwake_dns
  }

  domain            = "spanwake.dev"
  zone_id           = local.product_domains["spanwake.dev"].zone_id
  dkim_tokens       = aws_sesv2_email_identity.product["spanwake.dev"].dkim_signing_attributes[0].tokens
  inbound_smtp_host = local.inbound_smtp_host

  depends_on = [aws_ses_receipt_rule.inbound]
}

module "standupless_mail_records" {
  source = "./modules/product-mail-records"

  providers = {
    aws = aws.standupless_dns
  }

  domain            = "standupless.dev"
  zone_id           = local.product_domains["standupless.dev"].zone_id
  dkim_tokens       = aws_sesv2_email_identity.product["standupless.dev"].dkim_signing_attributes[0].tokens
  inbound_smtp_host = local.inbound_smtp_host

  depends_on = [aws_ses_receipt_rule.inbound]
}
