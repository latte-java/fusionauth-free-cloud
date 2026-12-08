/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.validation;

import module java.base;
import module org.lattejava.fafc;

import org.lattejava.fafc.model.Member;

public class MembershipValidator {
  private final DatabaseService databaseService;

  public MembershipValidator(DatabaseService databaseService) {
    this.databaseService = databaseService;
  }

  public Errors validateChangeRole(UUID organizationId, UUID targetUserId, Role newRole, User current) {
    Errors errors = new Errors();
    if (newRole == null) {
      errors.addFieldError("role", "[blank]role", "A role is required.");
      return errors;
    }

    if (current.userId().equals(targetUserId)) {
      errors.addGeneralError("[selfRoleChange]current", "You cannot change your own role.");
      return errors;
    }

    Optional<Member> target = databaseService.findMember(organizationId, targetUserId);
    if (target.isPresent() && newRole != Role.OWNER && isLastActiveOwner(target.get())) {
      errors.addGeneralError("[lastOwner]organization",
          "Cannot demote the last active owner of the organization [%s].", organizationId);
    }

    return errors;
  }

  public Errors validateLeave(UUID organizationId, User current) {
    Errors errors = new Errors();
    Optional<Member> member = databaseService.findMember(organizationId, current.userId());
    if (member.isPresent() && isLastActiveOwner(member.get())) {
      errors.addGeneralError("[lastOwner]organization",
          "Cannot leave the organization [%s] as the last active owner.", organizationId);
    }

    return errors;
  }

  public Errors validateRemove(UUID organizationId, UUID targetUserId, User current) {
    Errors errors = new Errors();
    if (current.userId().equals(targetUserId)) {
      errors.addGeneralError("[selfRemove]current", "You cannot remove yourself from the organization. Use Leave instead.");
      return errors;
    }

    Optional<Member> target = databaseService.findMember(organizationId, targetUserId);
    if (target.isPresent() && isLastActiveOwner(target.get())) {
      errors.addGeneralError("[lastOwner]organization",
          "Cannot remove the last active owner of the organization [%s].", organizationId);
    }

    return errors;
  }

  private boolean isLastActiveOwner(Member member) {
    if (member.role() != Role.OWNER || member.state() != MembershipState.ACTIVE) {
      return false;
    }

    return databaseService.findActiveOwners(member.organizationId()).size() <= 1;
  }
}
