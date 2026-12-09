output "identity_arn" {
  description = "ARN of the webbpulse.com SES domain identity."
  value       = module.mail_domain.identity_arn
}

output "dkim_status" {
  description = "Easy DKIM status of webbpulse.com as of the last refresh; SUCCESS once the three CNAMEs resolve."
  value       = module.mail_domain.dkim_status
}

output "zone_owner_records" {
  description = "Records webbpulse.com needs that this root does not write, for WebbPulse-Platform locals_dns.tf: MAIL FROM MX and SPF, apex TXT, DMARC. The apex MX is left out until the PLAT-116 cutover."
  value       = { for key, record in module.mail_domain.external_records : key => record if !startswith(key, "dkim_") }
}

output "inbound_bucket_name" {
  description = "Bucket SES writes raw inbound messages to, under inbound_object_prefix."
  value       = aws_s3_bucket.inbound.id
}

output "inbound_object_prefix" {
  description = "Key prefix of raw inbound messages; each object is named by its SES message id."
  value       = local.inbound_object_prefix
}

output "active_receipt_rule_set" {
  description = "Name of the active SES receipt rule set in this account and region."
  value       = aws_ses_active_receipt_rule_set.this.rule_set_name
}

output "forwarder_function_name" {
  description = "Name of the forwarder Lambda function."
  value       = module.forwarder.function_name
}

output "forwarder_log_group_name" {
  description = "CloudWatch log group of the forwarder Lambda function."
  value       = module.forwarder.log_group_name
}

output "forwarder_routes_parameter_name" {
  description = "SSM parameter holding the forwarder's routing document; edit it in place to add routes."
  value       = module.forwarder.routes_parameter_name
}

output "configuration_set_name" {
  description = "SES configuration set every send goes through, carrying the bounce, complaint and reject event destination."
  value       = aws_sesv2_configuration_set.this.configuration_set_name
}

output "ses_events_topic_arn" {
  description = "SNS topic for SES bounce, complaint and reject events and the reputation alarms."
  value       = aws_sns_topic.ses_events.arn
}

output "smtp_user_name" {
  description = "IAM user for Gmail send-as over SES SMTP. Its access key is minted outside Terraform and stored in 1Password, never in state."
  value       = aws_iam_user.smtp.name
}
