# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Configures the local FusionAuth of src/main/fusionauth/docker-compose.yml. `latte fusionauth` applies it.
#
# Every value here is for local development only. e2e/lib/env.ts reads the app's URL from this file.

terraform {
  required_version = ">= 1.10"

  required_providers {
    fusionauth = {
      source  = "fusionauth/fusionauth"
      version = "~> 1.3"
    }
  }
}

variable "host" {
  description = "Where FusionAuth's API answers."
  default     = "https://auth.fusionauth-free-cloud.test"
}

provider "fusionauth" {
  host = var.host
  # The default of KICKSTART_API_KEY in docker-compose.yml
  api_key = "ee01acf1-674b-44dc-bd3d-be4a60a3ff85-not-for-prod"
}

import {
  to = module.fusionauth.fusionauth_tenant.default
  id = "ae44a6d6-737f-4207-af7b-9586420a0953"
}

module "fusionauth" {
  source = "../configuration"

  admin_email    = "admin@fusionauth.io"
  admin_password = "password"
  # The same as fusionauth.apiKey in src/main/resources/config.properties
  app_api_key = "account-app-a3f1c7e29b5d48607c1e-not-for-prod"
  app_url        = "https://fusionauth-free-cloud.test"
  # The same as fusionauth.clientSecret in src/main/resources/config.properties
  client_secret = "super-secret-secret-that-should-be-regenerated-for-production"
  issuer        = "https://auth.fusionauth-free-cloud.test"

  # Mailpit, in the docker stack. It needs no login.
  smtp = {
    host     = "mailpit"
    port     = 1025
    security = "NONE"
  }

  # The tests run the app on port 8081
  test_redirect_urls = ["http://localhost:8081/oidc/logout-return", "http://localhost:8081/oidc/return"]

  test_user = {
    email    = "test@fusionauth.io"
    password = "password"
  }
}
