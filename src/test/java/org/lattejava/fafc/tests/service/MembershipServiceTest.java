/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.service;

import module java.base;
import module org.lattejava.fafc;
import module org.testng;

import org.lattejava.fafc.model.Member;
import org.lattejava.fafc.tests.*;

import static org.testng.Assert.*;

@Test
public class MembershipServiceTest extends BaseTest {
  private Organization organization;
  private MembershipService service;

  @BeforeClass
  public void beforeClass() {
    service = Services.membershipService();
  }

  @BeforeMethod
  public void beforeMethodOrganization() {
    organization = insertOrganization("members", "Members");
  }

  private static User user(Member member) {
    return new User(member.userId(), "user@example.com");
  }

  @Test
  public void acceptInvitation() {
    // Use case: Accepting a pending invitation makes the membership active and records when the user joined.
    Member pending = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.PENDING);
    Instant before = Instant.now().truncatedTo(ChronoUnit.MILLIS);

    service.acceptInvitation(organization.id(), pending.userId());

    Member after = db.findMember(organization.id(), pending.userId()).orElseThrow();
    assertEquals(after.state(), MembershipState.ACTIVE);
    assertFalse(after.joinedAt().isBefore(before));
    assertEquals(after.role(), Role.CONTRIBUTOR);
  }

  @Test
  public void acceptInvitation_notPending() {
    // Use case: Accepting does nothing for a membership that is already active or for a user with no membership.
    Member active = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.ACTIVE);
    UUID stranger = UUID.randomUUID();

    service.acceptInvitation(organization.id(), active.userId());
    service.acceptInvitation(organization.id(), stranger);

    assertEquals(db.findMember(organization.id(), active.userId()).orElseThrow(), active);
    assertTrue(db.findMember(organization.id(), stranger).isEmpty());
  }

  @Test
  public void changeRole() {
    // Use case: A member's role can be raised and lowered by another user while an active owner remains.
    Member owner = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    Member target = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.ACTIVE);

    // Promote the contributor.
    service.changeRole(organization.id(), target.userId(), Role.OWNER, user(owner));
    assertEquals(db.findMember(organization.id(), target.userId()).orElseThrow().role(), Role.OWNER);

    // Demote them again, which is allowed because another active owner remains.
    service.changeRole(organization.id(), target.userId(), Role.CONTRIBUTOR, user(owner));
    assertEquals(db.findMember(organization.id(), target.userId()).orElseThrow().role(), Role.CONTRIBUTOR);
  }

  @Test
  public void changeRole_lastOwner() {
    // Use case: The last active owner cannot be demoted, even when a pending owner exists, but can be kept as owner.
    Member owner = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.PENDING);
    Member contributor = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.ACTIVE);

    // The demotion is rejected and the role is kept.
    ValidationException e = expectThrows(ValidationException.class, () -> service.changeRole(organization.id(), owner.userId(), Role.CONTRIBUTOR, user(contributor)));
    assertGeneralError(e.errors(), "[lastOwner]organization", "Cannot demote the last active owner of the organization [" + organization.id() + "].");
    assertEquals(db.findMember(organization.id(), owner.userId()).orElseThrow(), owner);

    // Setting the same role is not a demotion.
    service.changeRole(organization.id(), owner.userId(), Role.OWNER, user(contributor));
    assertEquals(db.findMember(organization.id(), owner.userId()).orElseThrow(), owner);
  }

  @Test
  public void changeRole_missingRole() {
    // Use case: A role change without a role is rejected and the member keeps their role.
    Member owner = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    Member target = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.ACTIVE);

    ValidationException e = expectThrows(ValidationException.class, () -> service.changeRole(organization.id(), target.userId(), null, user(owner)));

    assertFieldError(e.errors(), "role", "[blank]role", "A role is required.");
    assertEquals(db.findMember(organization.id(), target.userId()).orElseThrow(), target);
  }

  @Test
  public void changeRole_notAMember() {
    // Use case: Changing the role of a user with no membership does nothing and creates no membership.
    Member owner = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    UUID stranger = UUID.randomUUID();

    service.changeRole(organization.id(), stranger, Role.OWNER, user(owner));

    assertEquals(db.listMembers(organization.id()), List.of(owner));
  }

  @Test
  public void changeRole_pendingOwner() {
    // Use case: A pending owner can be demoted, since they do not count as an active owner.
    Member owner = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    Member pending = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.PENDING);

    service.changeRole(organization.id(), pending.userId(), Role.CONTRIBUTOR, user(owner));

    assertEquals(db.findMember(organization.id(), pending.userId()).orElseThrow().role(), Role.CONTRIBUTOR);
  }

  @Test
  public void changeRole_self() {
    // Use case: A user cannot change their own role, even when another owner exists.
    Member owner = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);

    ValidationException e = expectThrows(ValidationException.class, () -> service.changeRole(organization.id(), owner.userId(), Role.CONTRIBUTOR, user(owner)));

    assertGeneralError(e.errors(), "[selfRoleChange]current", "You cannot change your own role.");
    assertEquals(db.findMember(organization.id(), owner.userId()).orElseThrow(), owner);
  }

  @Test
  public void declineInvitation() {
    // Use case: Declining a pending invitation deletes the membership.
    Member pending = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.PENDING);

    service.declineInvitation(organization.id(), pending.userId());

    assertTrue(db.findMember(organization.id(), pending.userId()).isEmpty());
  }

  @Test
  public void declineInvitation_notPending() {
    // Use case: Declining does nothing for a membership that is already active.
    Member active = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.ACTIVE);

    service.declineInvitation(organization.id(), active.userId());
    service.declineInvitation(organization.id(), UUID.randomUUID());

    assertEquals(db.listMembers(organization.id()), List.of(active));
  }

  @Test
  public void findAndList() {
    // Use case: Members are found one at a time and listed together, for the given organization only.
    Organization other = insertOrganization("other", "Other");
    Member owner = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    Member pending = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.PENDING);
    insertMember(other, owner.userId(), Role.CONTRIBUTOR, MembershipState.ACTIVE);

    assertEquals(service.findMember(organization.id(), owner.userId()).orElseThrow(), owner);
    assertTrue(service.findMember(organization.id(), UUID.randomUUID()).isEmpty());
    assertEquals(Set.copyOf(service.listMembers(organization.id())), Set.of(owner, pending));
    assertTrue(service.listMembers(UUID.randomUUID()).isEmpty());
  }

  @Test(dataProvider = "owners")
  public void isOwner(Role role, MembershipState state, boolean expected) {
    // Use case: A user is an owner only with the owner role and an accepted membership, and only of the organization
    // that the membership is for. A user with no membership is not an owner.
    Member member = insertMember(organization, UUID.randomUUID(), role, state);
    Organization other = insertOrganization("other", "Other");

    assertEquals(service.isOwner(organization.id(), user(member)), expected);
    assertFalse(service.isOwner(other.id(), user(member)));
    assertFalse(service.isOwner(organization.id(), new User(UUID.randomUUID(), "nobody@example.com")));
  }

  @DataProvider
  public Object[][] owners() {
    return new Object[][]{
        {Role.OWNER, MembershipState.ACTIVE, true},
        {Role.OWNER, MembershipState.PENDING, false},
        {Role.CONTRIBUTOR, MembershipState.ACTIVE, false},
        {Role.CONTRIBUTOR, MembershipState.PENDING, false}
    };
  }

  @Test
  public void leave() {
    // Use case: A contributor can leave, and an owner can leave while another active owner remains.
    Member owner1 = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    Member owner2 = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    Member contributor = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.ACTIVE);

    service.leave(organization.id(), user(contributor));
    service.leave(organization.id(), user(owner1));

    assertEquals(db.listMembers(organization.id()), List.of(owner2));
  }

  @Test
  public void leave_lastOwner() {
    // Use case: The last active owner cannot leave, even when a pending owner and other members exist.
    Member owner = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.PENDING);
    insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.ACTIVE);

    ValidationException e = expectThrows(ValidationException.class, () -> service.leave(organization.id(), user(owner)));

    assertGeneralError(e.errors(), "[lastOwner]organization", "Cannot leave the organization [" + organization.id() + "] as the last active owner.");
    assertEquals(db.findMember(organization.id(), owner.userId()).orElseThrow(), owner);
  }

  @Test
  public void leave_notAMember() {
    // Use case: Leaving an organization the user does not belong to does nothing.
    Member owner = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);

    service.leave(organization.id(), new User(UUID.randomUUID(), "stranger@example.com"));

    assertEquals(db.listMembers(organization.id()), List.of(owner));
  }

  @Test
  public void remove() {
    // Use case: A member can be removed by another user, including an owner while another active owner remains.
    Member owner1 = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    Member owner2 = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    Member contributor = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.ACTIVE);
    Member pending = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.PENDING);

    service.remove(organization.id(), contributor.userId(), user(owner1));
    service.remove(organization.id(), pending.userId(), user(owner1));
    service.remove(organization.id(), owner2.userId(), user(owner1));
    service.remove(organization.id(), UUID.randomUUID(), user(owner1));

    assertEquals(db.listMembers(organization.id()), List.of(owner1));
  }

  @Test
  public void remove_lastOwner() {
    // Use case: The last active owner cannot be removed.
    Member owner = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    Member contributor = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.ACTIVE);

    ValidationException e = expectThrows(ValidationException.class, () -> service.remove(organization.id(), owner.userId(), user(contributor)));

    assertGeneralError(e.errors(), "[lastOwner]organization", "Cannot remove the last active owner of the organization [" + organization.id() + "].");
    assertEquals(db.findMember(organization.id(), owner.userId()).orElseThrow(), owner);
  }

  @Test
  public void remove_self() {
    // Use case: A user cannot remove themselves, even when another owner exists.
    Member owner = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);

    ValidationException e = expectThrows(ValidationException.class, () -> service.remove(organization.id(), owner.userId(), user(owner)));

    assertGeneralError(e.errors(), "[selfRemove]current", "You cannot remove yourself from the organization. Use Leave instead.");
    assertEquals(db.findMember(organization.id(), owner.userId()).orElseThrow(), owner);
  }
}
