# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Section 3.1 of docs/design/2026-12-13-email-relay-design.md. The domain that every instance sends email from, and
# the DNS records that let SES sign and send for it. SES starts in its sandbox: ask AWS for production access in this
# Region once the identity shows as verified.

locals {
  mail_domain      = "mail.${var.domain}"
  mail_from_domain = "bounce.mail.${var.domain}"
}

# One identity covers every address at the domain. It is a domain of its own so that a cloud id can never be an
# address at the bare domain.
resource "aws_sesv2_email_identity" "mail" {
  email_identity = local.mail_domain
}

# SES gives three DKIM tokens. It marks the identity as verified once it can read all three records.
resource "aws_route53_record" "mail_dkim" {
  count = 3

  zone_id = aws_route53_zone.main.zone_id
  name    = "${aws_sesv2_email_identity.mail.dkim_signing_attributes[0].tokens[count.index]}._domainkey.${local.mail_domain}"
  type    = "CNAME"
  ttl     = 300
  records = ["${aws_sesv2_email_identity.mail.dkim_signing_attributes[0].tokens[count.index]}.dkim.amazonses.com"]
}

# Bounces come back to a name under the sender's domain, so that SPF lines up with it. A message is rejected, and not
# sent from an amazonses.com address, if the MX record below cannot be read.
resource "aws_sesv2_email_identity_mail_from_attributes" "mail" {
  email_identity         = aws_sesv2_email_identity.mail.email_identity
  mail_from_domain       = local.mail_from_domain
  behavior_on_mx_failure = "REJECT_MESSAGE"
}

resource "aws_route53_record" "mail_from_mx" {
  zone_id = aws_route53_zone.main.zone_id
  name    = local.mail_from_domain
  type    = "MX"
  ttl     = 300
  records = ["10 feedback-smtp.${var.region}.amazonses.com"]
}

resource "aws_route53_record" "mail_from_spf" {
  zone_id = aws_route53_zone.main.zone_id
  name    = local.mail_from_domain
  type    = "TXT"
  ttl     = 300
  records = ["v=spf1 include:amazonses.com ~all"]
}

# Only SES sends for this domain, and it signs everything, so a receiver can reject whatever fails.
resource "aws_route53_record" "mail_dmarc" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "_dmarc.${local.mail_domain}"
  type    = "TXT"
  ttl     = 300
  records = ["v=DMARC1; p=reject"]
}

# The email relay (section 5 of the design document) sends everything through SES with this one login. SES makes its
# SMTP password from the secret key of an IAM user, and takes no temporary credentials, so this is a user with a key
# and not a role. It may only send, only from the mail domain, and only through a configuration set, which is what
# each instance's tenant has. src/main/scripts/deploy-relay.sh puts the login in the Secret of the relay.
resource "aws_iam_user" "relay" {
  name = "${local.name}-mail-relay"
}

resource "aws_iam_user_policy" "relay" {
  user = aws_iam_user.relay.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "ses:SendRawEmail"
      # Every identity, not only the mail domain: while the account is in the SES sandbox, SES also checks this action
      # on the verified identity of each recipient. The condition still limits the sender to the mail domain.
      Resource = [
        "arn:aws:ses:${var.region}:${local.account_id}:identity/*",
        "arn:aws:ses:${var.region}:${local.account_id}:configuration-set/*",
      ]
      Condition = { StringLike = { "ses:FromAddress" = "*@${local.mail_domain}" } }
    }]
  })
}

resource "aws_iam_access_key" "relay" {
  user = aws_iam_user.relay.name
}

# The image of Postfix and Dovecot. src/main/scripts/deploy-relay.sh builds it and pushes it here.
resource "aws_ecr_repository" "relay" {
  name = "fusionauth-free-cloud/mail-relay"
}

# The account app creates one tenant and one configuration set per instance, and associates the set and the mail
# domain with the tenant.
resource "aws_iam_role_policy" "app_email" {
  role = aws_iam_role.app.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "ses:CreateConfigurationSet",
        "ses:CreateTenant",
        "ses:CreateTenantResourceAssociation",
        "ses:DeleteConfigurationSet",
        "ses:DeleteTenant",
        "ses:DeleteTenantResourceAssociation",
      ]
      Resource = "*"
    }]
  })
}

output "mail_identity_arn" {
  description = "The SES identity that every instance sends from. The setting provisioning.email.identityARN."
  value       = aws_sesv2_email_identity.mail.arn
}

output "relay_ecr_repository_url" {
  description = "Where deploy-relay.sh pushes the image of the email relay."
  value       = aws_ecr_repository.relay.repository_url
}

output "relay_smtp_username" {
  description = "The relay's login to the SES SMTP endpoint."
  value       = aws_iam_access_key.relay.id
}

output "relay_smtp_password" {
  description = "The password of that login."
  value       = aws_iam_access_key.relay.ses_smtp_password_v4
  sensitive   = true
}
