/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service;

import module java.base;
import module org.lattejava.fafc;

import org.lattejava.fafc.model.Member;

public class OrganizationService {
  private final DatabaseService databaseService;
  private final OrganizationValidator validator;

  public OrganizationService(DatabaseService databaseService) {
    this.databaseService = databaseService;
    this.validator = new OrganizationValidator(databaseService);
  }

  /**
   * Creates a new organization on behalf of {@code creator}. Only {@code input.cloudId()} and {@code input.name()} are
   * read from the supplied model. The service assigns the id and the creation time.
   *
   * @param input   The user-provided organization shape: the cloud id and the name.
   * @param creator The authenticated user creating the organization, who becomes its owner.
   * @return The persisted organization with all server-assigned fields populated.
   * @throws ValidationException If validation fails.
   */
  public Organization create(Organization input, User creator) {
    Errors errors = validator.validate(input);
    if (!errors.empty()) {
      throw new ValidationException(errors);
    }

    // Timestamps are stored in milliseconds, so truncate to return exactly what is stored
    Instant now = Instant.now().truncatedTo(ChronoUnit.MILLIS);
    Organization organization = new Organization(UUID.randomUUID(), input.cloudId(), input.name(), now);
    databaseService.insertOrganization(organization);

    Member ownership = new Member(organization.id(), creator.userId(), Role.OWNER, MembershipState.ACTIVE, null, null, now);
    databaseService.insertMember(ownership);

    return organization;
  }

  /**
   * Deletes the organization and all of its memberships.
   *
   * @param organization The organization to delete.
   */
  public void delete(Organization organization) {
    databaseService.deleteOrganization(organization.id());
  }

  public Optional<Organization> findByCloudId(String cloudId) {
    if (cloudId == null) {
      return Optional.empty();
    }

    return databaseService.findOrganizationByCloudId(cloudId.trim().toLowerCase(Locale.ROOT));
  }

  public Optional<Organization> findById(UUID id) {
    return databaseService.findOrganization(id);
  }

  /**
   * Lists the organizations that the user is a member of, whatever the state of the membership.
   *
   * @param user The user whose memberships drive the result.
   * @return The organizations.
   */
  public List<Organization> listForUser(User user) {
    return databaseService.listOrganizationsForUser(user.userId());
  }

  /**
   * Updates the name of the organization. The name is trimmed before it is persisted, matching the
   * {@link Organization} record's normalization.
   *
   * @param organization The organization to update. Only its id is used to target the row.
   * @param name         The new name.
   * @throws ValidationException If the name is blank or too long.
   */
  public void updateName(Organization organization, String name) {
    Errors errors = validator.validateUpdateName(name);
    if (!errors.empty()) {
      throw new ValidationException(errors);
    }

    databaseService.updateOrganizationName(organization.id(), name.trim());
  }
}
