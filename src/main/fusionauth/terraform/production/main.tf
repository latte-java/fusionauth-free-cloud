# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Configures the production FusionAuth at auth.fusionauth-free.cloud. Apply it after the first boot of FusionAuth,
# and again after any change to the configuration, the theme, or the email templates:
#   tofu init
#   tofu apply
#
# The secrets have no defaults. Put them in terraform.tfvars in this directory, which git ignores, or in TF_VAR_
# environment variables. The state file holds them too, so keep it off shared disks. Git ignores it as well.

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

variable "api_key" {
  description = "The API key that kickstart created, which is the KICKSTART_API_KEY of the FusionAuth pod."
  type        = string
  sensitive   = true
}

variable "app_api_key" {
  description = "The API key that the account app reads the emails of its users with. Make up a long random value. The account app's FUSIONAUTH_APIKEY must be the same."
  type        = string
  sensitive   = true
}

variable "client_secret" {
  description = "Client secret of the application. The account app's FUSIONAUTH_CLIENTSECRET must be the same."
  type        = string
  sensitive   = true
}

variable "smtp_host" {
  description = "The SMTP server. The default is Amazon SES in us-east-2."
  default     = "email-smtp.us-east-2.amazonaws.com"
}

variable "smtp_password" {
  description = "SMTP password."
  type        = string
  sensitive   = true
}

variable "smtp_username" {
  description = "SMTP username."
  type        = string
  sensitive   = true
}

provider "fusionauth" {
  host    = "https://auth.fusionauth-free.cloud"
  api_key = var.api_key
}

import {
  to = module.fusionauth.fusionauth_tenant.default
  id = "ae44a6d6-737f-4207-af7b-9586420a0953"
}

module "fusionauth" {
  source = "../configuration"

  admin_email    = var.admin_email
  admin_password = var.admin_password
  app_api_key    = var.app_api_key
  app_url        = "https://fusionauth-free.cloud"
  client_secret  = var.client_secret
  issuer         = "https://auth.fusionauth-free.cloud"

  smtp = {
    host     = var.smtp_host
    port     = 587
    security = "TLS"
    username = var.smtp_username
    password = var.smtp_password
  }
}
