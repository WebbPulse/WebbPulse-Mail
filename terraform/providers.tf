provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

provider "aws" {
  alias  = "dns"
  region = var.aws_region

  assume_role {
    role_arn = var.webbpulse_run_phase == "plan" ? var.route53_read_role_arn : var.route53_write_role_arn
  }

  default_tags {
    tags = local.common_tags
  }
}

provider "aws" {
  alias  = "carmodpicker_dns"
  region = var.aws_region

  assume_role {
    role_arn = local.product_dns_role_arns["carmodpicker.com"]
  }

  default_tags {
    tags = local.common_tags
  }
}

provider "aws" {
  alias  = "flagvane_dns"
  region = var.aws_region

  assume_role {
    role_arn = local.product_dns_role_arns["flagvane.dev"]
  }

  default_tags {
    tags = local.common_tags
  }
}

provider "aws" {
  alias  = "watchlamp_dns"
  region = var.aws_region

  assume_role {
    role_arn = local.product_dns_role_arns["watchlamp.dev"]
  }

  default_tags {
    tags = local.common_tags
  }
}

provider "aws" {
  alias  = "waxtrail_dns"
  region = var.aws_region

  assume_role {
    role_arn = local.product_dns_role_arns["waxtrail.dev"]
  }

  default_tags {
    tags = local.common_tags
  }
}

provider "aws" {
  alias  = "spanwake_dns"
  region = var.aws_region

  assume_role {
    role_arn = local.product_dns_role_arns["spanwake.dev"]
  }

  default_tags {
    tags = local.common_tags
  }
}

provider "aws" {
  alias  = "standupless_dns"
  region = var.aws_region

  assume_role {
    role_arn = local.product_dns_role_arns["standupless.dev"]
  }

  default_tags {
    tags = local.common_tags
  }
}
