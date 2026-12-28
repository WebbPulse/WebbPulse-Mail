output "mx_record" {
  description = "Name and values of the apex MX record."
  value = {
    name    = aws_route53_record.mx.name
    records = aws_route53_record.mx.records
  }
}
