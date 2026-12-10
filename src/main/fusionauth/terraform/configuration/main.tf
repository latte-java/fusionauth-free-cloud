# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# The configuration of the FusionAuth that the account app logs its users in with: the theme, the email template, the
# tenant, the application, and the users. It is the same for local development and for production. The two roots next
# to this directory, `local` and `production`, give it their own values.
#
# FusionAuth must be running, and its API key must exist, before this can be applied. Kickstart creates the key
# (src/main/fusionauth/kickstart/kickstart.json), because nothing else can create the first one.

terraform {
  required_version = ">= 1.10"

  required_providers {
    fusionauth = {
      source  = "fusionauth/fusionauth"
      version = "~> 1.3"
    }
  }
}

variable "admin_email" {
  description = "Email of the FusionAuth admin."
  type        = string
}

variable "admin_password" {
  description = "Password of the FusionAuth admin."
  type        = string
  sensitive   = true
}

variable "app_api_key" {
  description = "The API key that the account app reads the emails of its users with. The account app's fusionauth.apiKey setting must be the same."
  type        = string
  sensitive   = true
}

variable "app_url" {
  description = "Where the browser reaches the account app, without a trailing slash. The theme loads its images and fonts from here, and the application's redirect and logout URLs start with it."
  type        = string
}

variable "client_secret" {
  description = "Client secret of the application. The account app's fusionauth.clientSecret setting must be the same."
  type        = string
  sensitive   = true
}

variable "issuer" {
  description = "Issuer of the tenant. The account app's fusionauth.issuer setting must be the same."
  type        = string
}

variable "smtp" {
  description = "The SMTP server that sends the tenant's emails. The security is NONE, SSL or TLS. Leave the username and password out for a server that needs no login."
  sensitive   = true

  type = object({
    host     = string
    port     = number
    security = string
    username = optional(string)
    password = optional(string)
  })
}

variable "test_redirect_urls" {
  description = "Redirect URLs that only the tests use. Leave empty in production."
  type        = list(string)
  default     = []
}

variable "test_user" {
  description = "An ordinary user that is registered for the application, for local development. Leave null in production."
  sensitive   = true
  default     = null

  type = object({
    email    = string
    password = string
  })
}

locals {
  # Ids that the account app or FusionAuth itself knows. The application id is the account app's fusionauth.clientId
  # setting. The other two are the same in every FusionAuth. Kickstart gives the default tenant the id that each root
  # imports it with.
  application_id            = "878677c9-39bc-4a3b-9b65-5c6976caf905"
  default_theme_id          = "75a068fd-e94b-451a-9aeb-3ddb9a3b5987"
  fusionauth_application_id = "3c219e58-ed0e-4b18-ad48-f4f92793ae32"

  # The theme and email files, in src/main/fusionauth
  files = "${path.module}/../.."
}
