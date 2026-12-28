resource "aws_s3_bucket" "inbound" {
  bucket = local.inbound_bucket_name
}

resource "aws_s3_bucket_ownership_controls" "inbound" {
  bucket = aws_s3_bucket.inbound.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "inbound" {
  bucket = aws_s3_bucket.inbound.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "inbound" {
  bucket = aws_s3_bucket.inbound.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "inbound" {
  bucket = aws_s3_bucket.inbound.id

  rule {
    id     = "expire-raw-messages"
    status = "Enabled"

    filter {}

    expiration {
      days = var.message_retention_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }
  }

  rule {
    id     = "expire-test-inbox"
    status = "Enabled"

    filter {
      prefix = local.test_inbox_object_prefix
    }

    expiration {
      days = var.test_inbox_retention_days
    }
  }
}

data "aws_iam_policy_document" "inbound_bucket" {
  statement {
    sid     = "AllowSesPut"
    actions = ["s3:PutObject"]
    resources = [
      "${aws_s3_bucket.inbound.arn}/${local.inbound_object_prefix}*",
      "${aws_s3_bucket.inbound.arn}/${local.test_inbox_object_prefix}*",
    ]

    principals {
      type        = "Service"
      identifiers = ["ses.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceAccount"
      values   = [local.account_id]
    }

    condition {
      test     = "ArnLike"
      variable = "AWS:SourceArn"
      values   = ["arn:aws:ses:${var.aws_region}:${local.account_id}:receipt-rule-set/${local.rule_set_name}:receipt-rule/*"]
    }
  }

  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = [aws_s3_bucket.inbound.arn, "${aws_s3_bucket.inbound.arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "inbound" {
  bucket = aws_s3_bucket.inbound.id
  policy = data.aws_iam_policy_document.inbound_bucket.json

  depends_on = [aws_s3_bucket_public_access_block.inbound]
}

resource "aws_ses_receipt_rule_set" "this" {
  rule_set_name = local.rule_set_name
}

resource "aws_ses_active_receipt_rule_set" "this" {
  rule_set_name = aws_ses_receipt_rule_set.this.rule_set_name
}

resource "aws_ses_receipt_rule" "inbound" {
  name          = local.inbound_rule_name
  rule_set_name = aws_ses_receipt_rule_set.this.rule_set_name
  recipients    = local.receiving_domains
  enabled       = true
  scan_enabled  = true
  tls_policy    = "Optional"

  s3_action {
    position          = 1
    bucket_name       = aws_s3_bucket.inbound.id
    object_key_prefix = local.inbound_object_prefix
  }

  lambda_action {
    position        = 2
    function_arn    = module.forwarder.function_arn
    invocation_type = "Event"
  }

  depends_on = [
    aws_s3_bucket_policy.inbound,
    module.forwarder,
  ]
}
