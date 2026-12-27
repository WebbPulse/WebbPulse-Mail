variable "aws_region" {
  description = "Region SES receives and sends in. Inbound SES endpoints exist only in some regions, and the active receipt rule set is per region."
  type        = string
  default     = "us-west-2"
}

variable "environment" {
  description = "Deployment environment pushed by WebbPulse-Platform. This root has production only."
  type        = string
  default     = "production"

  validation {
    condition     = var.environment == "production"
    error_message = "WebbPulse-Mail has no staging: environment must be production."
  }
}

variable "staging_profile" {
  description = "Staging profile pushed by WebbPulse-Platform. Mail has no staging environment, so it is informational only."
  type        = string
  default     = "full"

  validation {
    condition     = contains(["none", "reduced", "full"], var.staging_profile)
    error_message = "staging_profile must be one of none, reduced or full."
  }
}

variable "staging_access_gate" {
  description = "Staging access gate flag pushed by WebbPulse-Platform. Mail has no web front end, so it must stay false."
  type        = bool
  default     = false
}

variable "staging_access_users" {
  description = "Staging access gate users pushed by WebbPulse-Platform. Mail has no web front end, so it must stay empty."
  type        = list(string)
  default     = []
}

variable "route53_zone_id" {
  description = "Hosted zone id of webbpulse.com, owned by WebbPulse-Platform in the management account. Only the Easy DKIM CNAMEs are written into it."
  type        = string

  validation {
    condition     = can(regex("^Z[A-Z0-9]+$", var.route53_zone_id))
    error_message = "route53_zone_id must be a Route 53 hosted zone id."
  }
}

variable "route53_write_role_arn" {
  description = "WebbPulse-Mail-Route53 in the management account, which may write CNAMEs at *._domainkey.webbpulse.com only. Pushed by WebbPulse-Platform."
  type        = string

  validation {
    condition     = can(regex("^arn:aws:iam::[0-9]{12}:role/.+$", var.route53_write_role_arn))
    error_message = "route53_write_role_arn must be an IAM role ARN."
  }
}

variable "route53_read_role_arn" {
  description = "Read-only counterpart of route53_write_role_arn, assumed during plans on the WebbPulse control plane. Pushed by WebbPulse-Platform."
  type        = string

  validation {
    condition     = can(regex("^arn:aws:iam::[0-9]{12}:role/.+$", var.route53_read_role_arn))
    error_message = "route53_read_role_arn must be an IAM role ARN."
  }
}

variable "webbpulse_run_phase" {
  description = "Run phase the WebbPulse control plane exports as TF_VAR_webbpulse_run_phase: plan assumes route53_read_role_arn and apply route53_write_role_arn. Ephemeral so a saved plan never carries plan into its apply."
  type        = string
  default     = "apply"
  ephemeral   = true

  validation {
    condition     = contains(["plan", "apply"], var.webbpulse_run_phase)
    error_message = "webbpulse_run_phase must be plan or apply."
  }
}

variable "forward_to" {
  description = "Seed for the forwarder's default destinations: where mail to any webbpulse.com address no route matches is delivered. Read once at create; edit the SSM routing parameter after that."
  type        = list(string)
  default     = ["tylert2610@gmail.com"]

  validation {
    condition     = length(var.forward_to) > 0
    error_message = "forward_to must name at least one destination, or every inbound message is dropped."
  }
}

variable "alert_emails" {
  description = "Addresses subscribed to the SES bounce, complaint, reject and reputation alarm topic. Each subscription must be confirmed from its inbox."
  type        = list(string)
  default     = ["tylert2610@gmail.com"]
}

variable "message_retention_days" {
  description = "Days a raw inbound message is kept in the inbound bucket before lifecycle expiry."
  type        = number
  default     = 30

  validation {
    condition     = var.message_retention_days >= 1 && floor(var.message_retention_days) == var.message_retention_days
    error_message = "message_retention_days must be a whole number of at least 1."
  }
}

variable "bounce_rate_alarm_threshold" {
  description = "Reputation.BounceRate at which the alarm fires, as a fraction. AWS reviews an account at 0.05."
  type        = number
  default     = 0.02
}

variable "complaint_rate_alarm_threshold" {
  description = "Reputation.ComplaintRate at which the alarm fires, as a fraction. AWS reviews an account at 0.001."
  type        = number
  default     = 0.0005
}

variable "trusted_sender_domains" {
  description = "From domains whose SES spam FAIL the forwarder excuses when the message passes DMARC: vendors whose verification codes and account mail must not be dropped. A subdomain of a listed domain matches; virus and DMARC failures always drop."
  type        = list(string)
  default     = ["microsoft.com", "accounts.google.com", "github.com"]

  validation {
    condition     = alltrue([for domain in var.trusted_sender_domains : can(regex("^([a-z0-9]([a-z0-9-]*[a-z0-9])?\\.)+[a-z]{2,}$", domain))])
    error_message = "trusted_sender_domains must hold lowercase domain names such as example.com."
  }
}

variable "test_inboxes" {
  description = "Store-only test inboxes, keyed by local part: mail to <key>@webbpulse.com is written under test-inbox/<key>/ in the inbound bucket and never forwarded, by its own receipt rule ahead of the catch-all and by the forwarder's store-only list. reader_principal_arns are the IAM roles, normally a product's staging e2e role, that may assume the inbox's reader role, which can list and get objects under that prefix only."
  type = map(object({
    reader_principal_arns = list(string)
  }))
  default = {
    flagvane-staging = {
      reader_principal_arns = ["arn:aws:iam::564612156413:role/flagvane-staging-github-actions-deploy"]
    }
  }

  validation {
    condition     = alltrue([for key in keys(var.test_inboxes) : can(regex("^[a-z0-9]+(-[a-z0-9]+)*$", key)) && length(key) <= 32])
    error_message = "Each test_inboxes key must be a lowercase local part of letters, digits and single hyphens, at most 32 characters, such as flagvane-staging."
  }

  validation {
    condition     = alltrue([for inbox in values(var.test_inboxes) : length(inbox.reader_principal_arns) > 0 && alltrue([for arn in inbox.reader_principal_arns : can(regex("^arn:aws:iam::[0-9]{12}:role/[A-Za-z0-9+=,.@_/-]+$", arn))])])
    error_message = "Each test inbox needs at least one reader in reader_principal_arns, and each must be an IAM role ARN."
  }
}

variable "test_inbox_retention_days" {
  description = "Days a message in a test inbox is kept before lifecycle expiry. Test mail can carry live tokens, so it is kept far shorter than message_retention_days."
  type        = number
  default     = 1

  validation {
    condition     = var.test_inbox_retention_days >= 1 && var.test_inbox_retention_days <= 7 && floor(var.test_inbox_retention_days) == var.test_inbox_retention_days
    error_message = "test_inbox_retention_days must be a whole number from 1 to 7."
  }
}
