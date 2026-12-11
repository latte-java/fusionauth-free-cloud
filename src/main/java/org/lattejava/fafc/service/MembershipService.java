/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service;

import module java.base;
import module org.lattejava.fafc;

import org.lattejava.fafc.model.Member;

public class MembershipService {
  private final DatabaseService databaseService;
  private final ProvisioningService provisioningService;
  private final MembershipValidator validator;

  public MembershipService(DatabaseService databaseService, ProvisioningService provisioningService) {
    this.databaseService = databaseService;
    this.provisioningService = provisioningService;
    this.validator = new MembershipValidator(databaseService);
  }

  /**
   * Makes a pending membership active, and lets the member log in to the organization's instance as an admin. Does
   * nothing if the user has no pending membership in the organization.
   *
   * @param organizationId The organization.
   * @param userId         The FusionAuth user UUID of the member.
   * @throws ProvisioningException If the account FusionAuth does not register the member. The membership is active
   *                               all the same, and repairing the login of the instance registers the member.
   */
  public void acceptInvitation(UUID organizationId, UUID userId) {
    Optional<Member> member = databaseService.findMember(organizationId, userId);
    if (member.isEmpty() || member.get().state() != MembershipState.PENDING) {
      return;
    }

    databaseService.updateMemberState(organizationId, userId, MembershipState.ACTIVE, Instant.now());
    provisioningService.memberJoined(organizationId, userId);
  }

  /**
   * Changes the role of a member.
   *
   * @param organizationId The organization.
   * @param targetUserId   The FusionAuth user UUID of the member to change.
   * @param newRole        The new role.
   * @param current        The authenticated user making the change.
   * @throws ValidationException If the role is missing, the user is changing their own role, or the change would
   *                             leave the organization without an active owner.
   */
  public void changeRole(UUID organizationId, UUID targetUserId, Role newRole, User current) {
    Errors errors = validator.validateChangeRole(organizationId, targetUserId, newRole, current);
    if (!errors.empty()) {
      throw new ValidationException(errors);
    }

    databaseService.updateMemberRole(organizationId, targetUserId, newRole);
  }

  /**
   * Deletes a pending membership. Does nothing if the user has no pending membership in the organization.
   *
   * @param organizationId The organization.
   * @param userId         The FusionAuth user UUID of the member.
   */
  public void declineInvitation(UUID organizationId, UUID userId) {
    Optional<Member> member = databaseService.findMember(organizationId, userId);
    if (member.isEmpty() || member.get().state() != MembershipState.PENDING) {
      return;
    }

    databaseService.deleteMember(organizationId, userId);
  }

  public Optional<Member> findMember(UUID organizationId, UUID userId) {
    return databaseService.findMember(organizationId, userId);
  }

  /**
   * @param organizationId The organization.
   * @param user           The user.
   * @return True if the user is an owner of the organization, and has accepted the membership.
   */
  public boolean isOwner(UUID organizationId, User user) {
    return databaseService.findMember(organizationId, user.userId())
                          .filter(member -> member.role() == Role.OWNER && member.state() == MembershipState.ACTIVE)
                          .isPresent();
  }

  /**
   * Removes the current user from the organization.
   *
   * @param organizationId The organization.
   * @param current        The authenticated user who is leaving.
   * @throws ValidationException   If the user is the last active owner.
   * @throws ProvisioningException If the account FusionAuth does not delete the user's registration with the
   *                               organization's instance. The user is then still a member.
   */
  public void leave(UUID organizationId, User current) {
    Errors errors = validator.validateLeave(organizationId, current);
    if (!errors.empty()) {
      throw new ValidationException(errors);
    }

    // The login to the instance goes first, so that a user who could not be stopped from logging in stays a member
    provisioningService.memberLeft(organizationId, current.userId());
    databaseService.deleteMember(organizationId, current.userId());
  }

  public List<Member> listMembers(UUID organizationId) {
    return databaseService.listMembers(organizationId);
  }

  /**
   * Removes another user from the organization.
   *
   * @param organizationId The organization.
   * @param targetUserId   The FusionAuth user UUID of the member to remove.
   * @param current        The authenticated user making the change.
   * @throws ValidationException   If the user is removing themselves or the target is the last active owner.
   * @throws ProvisioningException If the account FusionAuth does not delete the member's registration with the
   *                               organization's instance. The member is then not removed.
   */
  public void remove(UUID organizationId, UUID targetUserId, User current) {
    Errors errors = validator.validateRemove(organizationId, targetUserId, current);
    if (!errors.empty()) {
      throw new ValidationException(errors);
    }

    // The login to the instance goes first, so that a member who could not be stopped from logging in is not removed
    provisioningService.memberLeft(organizationId, targetUserId);
    databaseService.deleteMember(organizationId, targetUserId);
  }
}
