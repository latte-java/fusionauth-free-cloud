/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.validation;

import module java.base;
import module org.lattejava.fafc;

public class OrganizationValidator {
  public static final int CLOUD_ID_MAX_LENGTH = 30;
  public static final int CLOUD_ID_MIN_LENGTH = 3;
  public static final int NAME_MAX_LENGTH = 100;
  // Cloud ids that nobody may take. A cloud id becomes a DNS name of the platform's own domain, so these are the
  // labels that the platform uses itself, and the ones that a visitor would take for the platform's own pages.
  public static final Set<String> RESERVED_CLOUD_IDS = Set.of(
      "account", "accounts", "admin", "api", "app", "auth", "billing", "blog", "cdn", "dashboard", "docs", "durable",
      "ftp", "help", "login", "mail", "origin", "portal", "secure", "smtp", "sso", "staging", "static", "status",
      "support", "www"
  );
  private static final Pattern CLOUD_ID_CHARACTERS = Pattern.compile("[a-z0-9-]+");
  private final DatabaseService databaseService;

  public OrganizationValidator(DatabaseService databaseService) {
    this.databaseService = databaseService;
  }

  public Errors validate(Organization organization) {
    Errors errors = new Errors();
    if (organization == null) {
      errors.addGeneralError("[null]organization", "An organization is required.");
      return errors;
    }

    validateName(errors, organization.name());
    validateCloudId(errors, organization.cloudId());
    return errors;
  }

  public Errors validateUpdateName(String name) {
    Errors errors = new Errors();
    validateName(errors, name);
    return errors;
  }

  private void validateCloudId(Errors errors, String cloudId) {
    if (cloudId == null || cloudId.isBlank()) {
      errors.addFieldError("cloudId", "[blank]cloudId", "A cloud id is required.");
      return;
    }

    boolean formatValid = true;
    if (!CLOUD_ID_CHARACTERS.matcher(cloudId).matches()) {
      errors.addFieldError("cloudId", "[invalidCharacters]cloudId",
          "The cloud id [%s] is not valid. Use lowercase letters, numbers, and hyphens only.", cloudId);
      formatValid = false;
    }

    char first = cloudId.charAt(0);
    if (first < 'a' || first > 'z') {
      errors.addFieldError("cloudId", "[invalidStart]cloudId", "The cloud id [%s] must start with a letter.", cloudId);
      formatValid = false;
    }

    if (cloudId.endsWith("-")) {
      errors.addFieldError("cloudId", "[invalidEnd]cloudId",
          "The cloud id [%s] must end with a letter or number.", cloudId);
      formatValid = false;
    }

    if (cloudId.length() < CLOUD_ID_MIN_LENGTH) {
      errors.addFieldError("cloudId", "[tooShort]cloudId",
          "The cloud id is [%d] characters long. Cloud ids must be [%d] characters or more.", cloudId.length(), CLOUD_ID_MIN_LENGTH);
      formatValid = false;
    } else if (cloudId.length() > CLOUD_ID_MAX_LENGTH) {
      errors.addFieldError("cloudId", "[tooLong]cloudId",
          "The cloud id is [%d] characters long. Cloud ids must be [%d] characters or fewer.", cloudId.length(), CLOUD_ID_MAX_LENGTH);
      formatValid = false;
    }

    if (!formatValid) {
      return;
    }

    if (RESERVED_CLOUD_IDS.contains(cloudId)) {
      errors.addFieldError("cloudId", "[reserved]cloudId", "The cloud id [%s] is reserved.", cloudId);
    } else if (databaseService.findOrganizationByCloudId(cloudId).isPresent()) {
      errors.addFieldError("cloudId", "[duplicate]cloudId", "The cloud id [%s] is already taken.", cloudId);
    }
  }

  private void validateName(Errors errors, String name) {
    String trimmed = name == null ? "" : name.trim();
    if (trimmed.isEmpty()) {
      errors.addFieldError("name", "[blank]name", "A name is required.");
    } else if (trimmed.length() > NAME_MAX_LENGTH) {
      errors.addFieldError("name", "[tooLong]name",
          "The name is [%d] characters long. Names must be [%d] characters or fewer.", trimmed.length(), NAME_MAX_LENGTH);
    }
  }
}
