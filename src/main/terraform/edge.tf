# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Section 3 of the architecture document: DNS, certificates, and CloudFront SaaS Manager.
# The account app creates the distribution tenants and the cloud id records.

resource "aws_route53_zone" "main" {
  name = var.domain
}

# CloudFront only reads certificates from us-east-1. The bare domain is the account app. It is on this certificate
# because CloudFront rejected a certificate of its own on the app's tenant.
resource "aws_acm_certificate" "edge" {
  region                    = "us-east-1"
  domain_name               = "*.${var.domain}"
  subject_alternative_names = ["*.durable.${var.domain}", var.domain]
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_acm_certificate" "origin" {
  domain_name       = "*.origin.${var.domain}"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "certificate" {
  for_each = merge(
    { for option in aws_acm_certificate.edge.domain_validation_options : option.domain_name => option },
    { for option in aws_acm_certificate.origin.domain_validation_options : option.domain_name => option },
  )

  # ACM validates the bare domain and *.<domain> with the same record, so two keys write one record.
  allow_overwrite = true

  zone_id = aws_route53_zone.main.zone_id
  name    = each.value.resource_record_name
  type    = each.value.resource_record_type
  ttl     = 300
  records = [each.value.resource_record_value]
}

resource "aws_acm_certificate_validation" "edge" {
  region          = "us-east-1"
  certificate_arn = aws_acm_certificate.edge.arn
  depends_on      = [aws_route53_record.certificate]
}

resource "aws_acm_certificate_validation" "origin" {
  certificate_arn = aws_acm_certificate.origin.arn
  depends_on      = [aws_route53_record.certificate]
}

resource "aws_route53_record" "durable" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "*.durable.${var.domain}"
  type    = "CNAME"
  ttl     = 300
  records = [aws_cloudfront_connection_group.main.routing_endpoint]
}

# Every cloud id name resolves to CloudFront from the moment its tenant exists. The account app still adds a record
# that points each cloud id at its durable name, but nothing waits for that record to spread. A more specific record,
# such as the two wildcards around this one, always wins over it.
resource "aws_route53_record" "cloud" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "*.${var.domain}"
  type    = "CNAME"
  ttl     = 300
  records = [aws_cloudfront_connection_group.main.routing_endpoint]
}

resource "aws_route53_record" "origin" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "*.origin.${var.domain}"
  type    = "A"

  alias {
    name                   = aws_lb.main.dns_name
    zone_id                = aws_lb.main.zone_id
    evaluate_target_health = false
  }
}

data "aws_cloudfront_cache_policy" "disabled" {
  name = "Managed-CachingDisabled"
}

data "aws_cloudfront_origin_request_policy" "all_except_host" {
  name = "Managed-AllViewerExceptHostHeader"
}

resource "aws_cloudfront_response_headers_policy" "main" {
  name = local.name

  security_headers_config {
    strict_transport_security {
      access_control_max_age_sec = 31536000
      override                   = true
    }

    content_type_options {
      override = true
    }

    referrer_policy {
      referrer_policy = "strict-origin-when-cross-origin"
      override        = true
    }
  }
}

resource "aws_cloudfront_function" "forwarded_host" {
  name    = "${local.name}-forwarded-host"
  runtime = "cloudfront-js-2.0"

  # The second half of the login from the account home page. See content_type below for the first half.
  #
  # FusionAuth's admin pages start their own login and do not pass an idp_hint on. When the browser has the cookie
  # that content_type set, the hint is added here to the login request of the admin application, and FusionAuth then
  # sends the browser straight to that identity provider, with no login page.
  code = <<-EOT
    var ADMIN_CLIENT_ID = '3c219e58-ed0e-4b18-ad48-f4f92793ae32';
    var UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

    function handler(event) {
      var request = event.request;
      var host = request.headers.host.value;
      request.headers['x-forwarded-host'] = {value: host};
      request.headers['x-forwarded-server'] = {value: host};

      var query = request.querystring;
      var cookie = request.cookies['fafc-idp-hint'];
      if (request.uri === '/oauth2/authorize' && cookie && UUID.test(cookie.value) && !query.idp_hint &&
          query.client_id && query.client_id.value === ADMIN_CLIENT_ID) {
        query.idp_hint = {value: cookie.value};
      }

      return request;
    }
  EOT
}

# FusionAuth's logout page loads /admin/single-logout in a hidden frame, and that answer is empty and has no content
# type. The policy above adds nosniff to it, and Safari downloads a framed answer that has nosniff and no content type.
# Naming a type stops the download.
resource "aws_cloudfront_function" "content_type" {
  name    = "${local.name}-content-type"
  runtime = "cloudfront-js-2.0"

  # It is also the first half of the login from the account home page, whose "Go to your instance" button links to
  # /admin/?idp_hint=<provider id>. The hint is kept in a cookie for one minute, and only for the login request, where
  # forwarded_host above reads it.
  code = <<-EOT
    var UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

    function handler(event) {
      var request = event.request;
      var response = event.response;
      if (!response.headers['content-type']) {
        response.headers['content-type'] = {value: 'text/plain'};
      }

      var hint = request.querystring.idp_hint;
      if (request.uri === '/admin/' && hint && UUID.test(hint.value)) {
        response.cookies = response.cookies || {};
        response.cookies['fafc-idp-hint'] = {
          value: hint.value,
          attributes: 'Max-Age=60; Path=/oauth2/authorize; Secure; HttpOnly; SameSite=Lax'
        };
      }

      return response;
    }
  EOT
}

resource "aws_cloudfront_vpc_origin" "alb" {
  vpc_origin_endpoint_config {
    name                   = local.name
    arn                    = aws_lb.main.arn
    http_port              = 80
    https_port             = 443
    origin_protocol_policy = "https-only"

    origin_ssl_protocols {
      items    = ["TLSv1.2"]
      quantity = 1
    }
  }
}

# The account app must pass this group's id when it creates a tenant, unless CloudFront marks this group as the default.
resource "aws_cloudfront_connection_group" "main" {
  name         = local.name
  ipv6_enabled = true
}

resource "aws_cloudfront_multitenant_distribution" "main" {
  comment      = "FusionAuth Free Cloud"
  enabled      = true
  http_version = "http2and3"

  origin {
    id          = "alb"
    domain_name = "{{durableId}}.origin.${var.domain}"

    vpc_origin_config {
      vpc_origin_id = aws_cloudfront_vpc_origin.alb.id
    }
  }

  default_cache_behavior {
    target_origin_id           = "alb"
    viewer_protocol_policy     = "redirect-to-https"
    cache_policy_id            = data.aws_cloudfront_cache_policy.disabled.id
    origin_request_policy_id   = data.aws_cloudfront_origin_request_policy.all_except_host.id
    response_headers_policy_id = aws_cloudfront_response_headers_policy.main.id

    allowed_methods {
      items          = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
      cached_methods = ["GET", "HEAD"]
    }

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.forwarded_host.arn
    }

    function_association {
      event_type   = "viewer-response"
      function_arn = aws_cloudfront_function.content_type.arn
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.edge.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  tenant_config {
    parameter_definition {
      name = "durableId"

      definition {
        string_schema {
          required = true
        }
      }
    }
  }
}

# The tenant of the FusionAuth that the account app logs its users in with. Every other tenant belongs to a customer
# instance and is created by the account app. The wildcard record above already answers for the name, and the
# distribution's certificate covers it. src/main/scripts/install-auth.sh installs what the tenant points at.
resource "aws_cloudfront_distribution_tenant" "auth" {
  name                = "auth"
  distribution_id     = aws_cloudfront_multitenant_distribution.main.id
  connection_group_id = aws_cloudfront_connection_group.main.id
  enabled             = true

  domain {
    domain = "auth.${var.domain}"
  }

  parameter {
    name  = "durableId"
    value = "auth"
  }
}

# The tenant of the account app, at the bare domain. src/main/scripts/deploy-app.sh installs what the tenant points
# at.
resource "aws_cloudfront_distribution_tenant" "app" {
  name                = "app"
  distribution_id     = aws_cloudfront_multitenant_distribution.main.id
  connection_group_id = aws_cloudfront_connection_group.main.id
  enabled             = true

  domain {
    domain = var.domain
  }

  parameter {
    name  = "durableId"
    value = "app"
  }
}

# A bare domain cannot hold a CNAME, so these are alias records. Z2FDTNDATAQYW2 is the zone of every CloudFront name.
resource "aws_route53_record" "app" {
  for_each = toset(["A", "AAAA"])

  zone_id = aws_route53_zone.main.zone_id
  name    = var.domain
  type    = each.key

  alias {
    name                   = aws_cloudfront_connection_group.main.routing_endpoint
    zone_id                = "Z2FDTNDATAQYW2"
    evaluate_target_health = false
  }
}
