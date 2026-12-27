resource "aws_ses_receipt_rule" "test_inbox" {
  for_each = local.test_inboxes

  name          = each.value.rule_name
  rule_set_name = aws_ses_receipt_rule_set.this.rule_set_name
  recipients    = [each.value.address]
  enabled       = true
  scan_enabled  = true
  tls_policy    = "Optional"

  s3_action {
    position          = 1
    bucket_name       = aws_s3_bucket.inbound.id
    object_key_prefix = each.value.object_prefix
  }

  stop_action {
    position = 2
    scope    = "RuleSet"
  }

  depends_on = [aws_s3_bucket_policy.inbound]
}

data "aws_iam_policy_document" "test_inbox_trust" {
  for_each = local.test_inboxes

  statement {
    sid     = "AssumeFromProductE2e"
    actions = ["sts:AssumeRole", "sts:TagSession"]

    principals {
      type        = "AWS"
      identifiers = [for account_id in each.value.reader_account_ids : "arn:aws:iam::${account_id}:root"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:PrincipalArn"
      values   = each.value.reader_principal_arns
    }
  }
}

data "aws_iam_policy_document" "test_inbox_read" {
  for_each = local.test_inboxes

  statement {
    sid       = "ListOwnPrefix"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.inbound.arn]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["${each.value.object_prefix}*"]
    }
  }

  statement {
    sid       = "ReadOwnPrefix"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.inbound.arn}/${each.value.object_prefix}*"]
  }
}

resource "aws_iam_role" "test_inbox_reader" {
  for_each = local.test_inboxes

  name                 = each.value.rule_name
  description          = "Lets ${each.key} e2e read the mail SES stored for ${each.value.address}, under ${each.value.object_prefix} only."
  assume_role_policy   = data.aws_iam_policy_document.test_inbox_trust[each.key].json
  max_session_duration = 3600
}

resource "aws_iam_role_policy" "test_inbox_reader" {
  for_each = local.test_inboxes

  name   = "read-test-inbox"
  role   = aws_iam_role.test_inbox_reader[each.key].id
  policy = data.aws_iam_policy_document.test_inbox_read[each.key].json
}
