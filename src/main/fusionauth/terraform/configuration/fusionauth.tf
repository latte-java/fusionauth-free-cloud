# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT

# Theme. It starts as a copy of FusionAuth's default theme, and only the templates below are its own. The copy is made
# once, when the theme is created, so a later FusionAuth version does not change the other templates.
resource "fusionauth_theme" "main" {
  name            = "FusionAuth Free Cloud"
  source_theme_id = local.default_theme_id
  stylesheet      = file("${local.files}/theme/stylesheet.css")

  # helpers.ftl holds the app's URL as the text #{appURL}.
  helpers          = replace(file("${local.files}/theme/helpers.ftl"), "#{appURL}", var.app_url)
  oauth2_authorize = file("${local.files}/theme/oauth2Authorize.ftl")
  oauth2_error     = file("${local.files}/theme/oauth2Error.ftl")
  oauth2_register  = file("${local.files}/theme/oauth2Register.ftl")
}

resource "fusionauth_email" "forgot_password" {
  name                  = "[FusionAuth Free Cloud] Forgot password"
  default_from_name     = "FusionAuth Free Cloud"
  default_subject       = "Reset your FusionAuth Free Cloud password"
  default_html_template = file("${local.files}/email/forgot-password.html.ftl")
  default_text_template = file("${local.files}/email/forgot-password.txt.ftl")
}

# The default tenant exists in every FusionAuth, so each root imports it.
#
# The provider sends the whole tenant on every change, and writes its own default for a setting that is not named
# here. Where its default differs from FusionAuth's, the setting is named below with FusionAuth's value, so that
# importing the tenant changes nothing but the issuer, the theme, and the email settings. After a FusionAuth or
# provider upgrade, read the plan for the tenant before applying it.
resource "fusionauth_tenant" "default" {
  name     = "Default"
  issuer   = var.issuer
  theme_id = fusionauth_theme.main.id

  email_configuration {
    default_from_email                  = "noreply@fusionauth-free.cloud"
    default_from_name                   = "FusionAuth Free Cloud"
    forgot_password_email_template_id   = fusionauth_email.forgot_password.id
    host                                = var.smtp.host
    implicit_email_verification_allowed = true
    password                            = var.smtp.password
    port                                = var.smtp.port
    security                            = var.smtp.security
    username                            = var.smtp.username
  }

  jwt_configuration {
    refresh_token_revocation_policy_on_login_prevented = true
    refresh_token_revocation_policy_on_password_change = true
  }

  phone_configuration {
    implicit_phone_verification_allowed = true
  }
}

resource "fusionauth_key" "access_token" {
  name      = "FusionAuth Free Cloud access token"
  algorithm = "ES384"
  length    = 384
}

resource "fusionauth_key" "id_token" {
  name      = "FusionAuth Free Cloud ID token"
  algorithm = "ES384"
  length    = 384
}

resource "fusionauth_lambda" "access_token_populate" {
  name        = "[FusionAuth Free Cloud] Access token populate"
  type        = "JWTPopulate"
  engine_type = "GraalJS"

  body = <<-EOT
    function populate(jwt, user, registration) {
      jwt.email = user.email;
    }
  EOT
}

# As with the tenant, a setting is named here with FusionAuth's own value where the provider's default differs from
# it: the login API's authentication, the scopes, and the registration fields.
resource "fusionauth_application" "main" {
  application_id = local.application_id
  tenant_id      = fusionauth_tenant.default.id
  name           = "FusionAuth Free Cloud"

  oauth_configuration {
    authorized_redirect_urls = concat(
      ["${var.app_url}/oidc/logout-return", "${var.app_url}/oidc/return"],
      var.test_redirect_urls,
    )
    client_secret           = var.client_secret
    enabled_grants          = ["authorization_code", "refresh_token"]
    generate_refresh_tokens = true
    logout_url              = "${var.app_url}/oidc/logout-return"
    require_registration    = true
    scope_handling_policy   = "Strict"
    unknown_scope_policy    = "Reject"

    provided_scope_policy {
      address {
        enabled  = true
        required = false
      }
      email {
        enabled  = true
        required = false
      }
      phone {
        enabled  = true
        required = false
      }
      profile {
        enabled  = true
        required = false
      }
    }
  }

  jwt_configuration {
    enabled         = true
    access_token_id = fusionauth_key.access_token.id
    id_token_key_id = fusionauth_key.id_token.id
  }

  lambda_configuration {
    access_token_populate_id = fusionauth_lambda.access_token_populate.id
  }

  login_configuration {
    require_authentication = true
  }

  # Basic registration asks for the email and the password only.
  registration_configuration {
    enabled = true
    type    = "basic"

    birth_date {
      enabled  = false
      required = false
    }
    first_name {
      enabled  = false
      required = false
    }
    full_name {
      enabled  = false
      required = false
    }
    last_name {
      enabled  = false
      required = false
    }
    middle_name {
      enabled  = false
      required = false
    }
    mobile_phone {
      enabled  = false
      required = false
    }
    preferred_languages {
      enabled  = false
      required = false
    }
  }
}

# The account app stores only the ids of its users, and reads their emails with this key. It also creates one
# application for each customer instance, which the instance's identity provider logs in with, and registers the
# members of the organization with that application. The key can do nothing else.
resource "fusionauth_api_key" "app" {
  key         = var.app_api_key
  description = "The account app reads emails with it, and manages the application and registrations of each instance."

  permissions_endpoints {
    endpoint = "/api/application"
    delete   = true
    get      = true
    post     = true
    put      = true
  }

  permissions_endpoints {
    endpoint = "/api/user/registration"
    delete   = true
    get      = true
    post     = true
  }

  permissions_endpoints {
    endpoint = "/api/user/search"
    post     = true
  }
}

resource "fusionauth_application_role" "admin" {
  application_id = fusionauth_application.main.id
  name           = "admin"
  is_default     = false
  is_super_role  = true
}

resource "fusionauth_application_role" "user" {
  application_id = fusionauth_application.main.id
  name           = "user"
  is_default     = true
  is_super_role  = false
}

# The admin of FusionAuth itself. Without an admin, FusionAuth shows its setup wizard.
resource "fusionauth_user" "admin" {
  tenant_id         = fusionauth_tenant.default.id
  email             = var.admin_email
  password          = var.admin_password
  skip_verification = true
}

resource "fusionauth_registration" "admin" {
  user_id        = fusionauth_user.admin.id
  application_id = local.fusionauth_application_id
  roles          = ["admin"]
}

# The same user is an admin of the account app, which lets it see the admin pages.
resource "fusionauth_registration" "app_admin" {
  user_id        = fusionauth_user.admin.id
  application_id = fusionauth_application.main.id
  roles          = [fusionauth_application_role.admin.name]
}

resource "fusionauth_user" "test" {
  count = var.test_user == null ? 0 : 1

  tenant_id         = fusionauth_tenant.default.id
  email             = var.test_user.email
  password          = var.test_user.password
  skip_verification = true
}

resource "fusionauth_registration" "test" {
  count = var.test_user == null ? 0 : 1

  user_id        = fusionauth_user.test[0].id
  application_id = fusionauth_application.main.id
  roles          = [fusionauth_application_role.user.name]
}
