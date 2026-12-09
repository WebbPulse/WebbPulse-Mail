resource "aws_iam_user" "smtp" {
  name = "${local.name}-smtp"
  path = "/ses-smtp/"
}

data "aws_iam_policy_document" "smtp" {
  statement {
    sid     = "SendAsWebbpulse"
    actions = ["ses:SendRawEmail"]
    resources = [
      module.mail_domain.identity_arn,
      aws_sesv2_configuration_set.this.arn,
    ]

    condition {
      test     = "StringLike"
      variable = "ses:FromAddress"
      values   = [local.smtp_from_pattern]
    }
  }
}

resource "aws_iam_user_policy" "smtp" {
  name   = "ses-send-raw-email"
  user   = aws_iam_user.smtp.name
  policy = data.aws_iam_policy_document.smtp.json
}
