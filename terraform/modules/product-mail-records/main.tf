resource "aws_route53_record" "dkim" {
  count = 3

  allow_overwrite = false

  zone_id = var.zone_id
  name    = "${var.dkim_tokens[count.index]}._domainkey.${var.domain}"
  type    = "CNAME"
  ttl     = 300
  records = ["${var.dkim_tokens[count.index]}.dkim.amazonses.com"]
}

resource "aws_route53_record" "mx" {
  allow_overwrite = false

  zone_id = var.zone_id
  name    = var.domain
  type    = "MX"
  ttl     = 300
  records = ["10 ${var.inbound_smtp_host}"]

  depends_on = [aws_route53_record.dkim]
}
