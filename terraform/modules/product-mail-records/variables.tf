variable "domain" {
  description = "Product domain whose mail this account receives, such as carmodpicker.com."
  type        = string

  validation {
    condition     = can(regex("^([a-z0-9]([a-z0-9-]*[a-z0-9])?\\.)+[a-z]{2,}$", var.domain))
    error_message = "domain must be a lowercase domain name such as example.com."
  }
}

variable "zone_id" {
  description = "Hosted zone id of the product domain, in the product's production account."
  type        = string

  validation {
    condition     = can(regex("^Z[A-Z0-9]+$", var.zone_id))
    error_message = "zone_id must be a Route 53 hosted zone id."
  }
}

variable "dkim_tokens" {
  description = "The three Easy DKIM tokens of the domain's SES identity in the mail account."
  type        = list(string)
}

variable "inbound_smtp_host" {
  description = "SES inbound SMTP endpoint the apex MX points at."
  type        = string
}
