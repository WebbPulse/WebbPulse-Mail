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
