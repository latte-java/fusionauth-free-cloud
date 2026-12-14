/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.db;

import module java.base;
import module java.sql;
import module org.lattejava.fafc;
import module org.testng;

import java.sql.Connection;
import java.sql.Statement;
import org.lattejava.fafc.model.Member;
import org.lattejava.fafc.tests.*;

import static org.testng.Assert.*;

@Test
public class DatabaseServiceTest extends BaseTest {
  @Test
  public void claimDeployment() {
    // Use case: One app process at a time holds the claim on a deployment. Another process gets the claim only when
    // it is released or has ended, and a process can renew and release only a claim that it holds.
    Organization organization = insertOrganization("claimed", "Claimed");
    insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Organization other = insertOrganization("other", "Other");
    insertDeployment(other, DeploymentState.CREATING_DATABASE);
    UUID id = organization.id();
    Instant now = Instant.ofEpochMilli(10_000L);
    Instant later = Instant.ofEpochMilli(20_000L);

    // The first process gets the claim, can take it again, and keeps the second process out.
    assertTrue(db.claimDeployment(id, "first", now, later));
    assertTrue(db.claimDeployment(id, "first", now, later));
    assertFalse(db.claimDeployment(id, "second", now, later));
    assertFalse(db.claimDeployment(id, "second", later, later.plusSeconds(1)));

    // Only the holder renews the claim. A renewal covers just the deployments that the process holds.
    assertEquals(db.renewDeploymentClaims(List.of(id, other.id()), "second", later), Set.of());
    assertEquals(db.renewDeploymentClaims(List.of(id, other.id()), "first", later.plusSeconds(10)), Set.of(id));
    assertFalse(db.claimDeployment(id, "second", later.plusSeconds(1), later.plusSeconds(20)));

    // A claim that has ended can be taken, and its old holder can no longer renew or release it.
    assertTrue(db.claimDeployment(id, "second", later.plusSeconds(11), later.plusSeconds(20)));
    assertEquals(db.renewDeploymentClaims(List.of(id), "first", later.plusSeconds(30)), Set.of());
    db.releaseDeploymentClaim(id, "first");
    assertFalse(db.claimDeployment(id, "third", later.plusSeconds(12), later.plusSeconds(20)));

    // A released claim can be taken at once. The other deployment was never claimed.
    db.releaseDeploymentClaim(id, "second");
    assertTrue(db.claimDeployment(id, "third", later.plusSeconds(12), later.plusSeconds(20)));
    assertTrue(db.claimDeployment(other.id(), "second", now, later));

    // There is nothing to claim for an organization without a deployment.
    assertFalse(db.claimDeployment(UUID.randomUUID(), "first", now, later));
  }

  @Test
  public void deleteOrganization_cascades() {
    // Use case: Deleting an organization removes its members and its deployment, and leaves other organizations alone.
    Organization doomed = insertOrganization("doomed", "Doomed");
    Organization kept = insertOrganization("kept", "Kept");
    UUID userId = UUID.randomUUID();
    insertMember(doomed, userId, Role.OWNER, MembershipState.ACTIVE);
    insertMember(kept, userId, Role.OWNER, MembershipState.ACTIVE);
    insertDeployment(doomed, DeploymentState.DONE);
    Deployment keptDeployment = insertDeployment(kept, DeploymentState.DONE);

    db.deleteOrganization(doomed.id());

    assertTrue(db.findOrganization(doomed.id()).isEmpty());
    assertTrue(db.listMembers(doomed.id()).isEmpty());
    assertTrue(db.findDeployment(doomed.id()).isEmpty());
    assertEquals(db.findOrganization(kept.id()).orElseThrow(), kept);
    assertEquals(db.listMembers(kept.id()).size(), 1);
    assertEquals(db.findDeployment(kept.id()).orElseThrow(), keptDeployment);
  }

  @Test
  public void findDeployment_absent() {
    // Use case: Looking up the deployment of an organization that has none returns empty.
    Organization organization = insertOrganization("undeployed", "Undeployed");
    assertTrue(db.findDeployment(organization.id()).isEmpty());
  }

  @DataProvider
  public Object[][] deploymentStates() {
    return Arrays.stream(DeploymentState.values()).map(state -> new Object[]{state}).toArray(Object[][]::new);
  }

  @Test
  public void findActiveOwners() {
    // Use case: Only members that are both owners and active are returned, and only for the given organization.
    Organization organization = insertOrganization("owners", "Owners");
    Organization other = insertOrganization("other", "Other");
    Member owner1 = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    Member owner2 = insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);
    insertMember(organization, UUID.randomUUID(), Role.OWNER, MembershipState.PENDING);
    insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.ACTIVE);
    insertMember(other, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);

    assertEquals(Set.copyOf(db.findActiveOwners(organization.id())), Set.of(owner1, owner2));
  }

  @Test
  public void findOrganization_absent() {
    // Use case: Looking up an organization that does not exist returns empty, by id and by cloud id.
    assertTrue(db.findOrganization(UUID.randomUUID()).isEmpty());
    assertTrue(db.findOrganizationByCloudId("missing").isEmpty());
  }

  @Test(dataProvider = "deploymentStates")
  public void insertDeployment_allStates(DeploymentState state) {
    // Use case: A deployment round-trips in every state.
    Organization organization = insertOrganization("deployed", "Deployed");
    Deployment deployment = new Deployment(organization.id(), Instance.newDurableId(), state, Instant.ofEpochMilli(1714867200003L));
    db.insertDeployment(deployment);

    assertEquals(db.findDeployment(organization.id()).orElseThrow(), deployment);
  }

  @Test
  public void insertDeployment_duplicate() {
    // Use case: An organization can only have one deployment.
    Organization organization = insertOrganization("once", "Once");
    insertDeployment(organization, DeploymentState.CREATING_DATABASE);

    RuntimeException e = expectThrows(RuntimeException.class, () -> insertDeployment(organization, DeploymentState.DONE));
    assertTrue(e.getMessage().contains("deployments_pkey"), e.getMessage());
  }

  @Test
  public void insertDeployment_unknownOrganization() {
    // Use case: A deployment cannot be added for an organization that does not exist.
    Organization missing = new Organization(UUID.randomUUID(), "missing", "Missing", Instant.ofEpochMilli(1L));

    RuntimeException e = expectThrows(RuntimeException.class, () -> insertDeployment(missing, DeploymentState.CREATING_DATABASE));
    assertTrue(e.getMessage().contains("deployments_organization_id_fkey"), e.getMessage());
  }

  @Test
  public void insertMember_allFields() {
    // Use case: A member round-trips with every field, including the null ones, and can then be deleted.
    Organization organization = insertOrganization("members", "Members");
    UUID inviter = UUID.randomUUID();
    Member pending = new Member(organization.id(), UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.PENDING, inviter, Instant.ofEpochMilli(1714867200001L), null);
    Member active = new Member(organization.id(), UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE, null, null, Instant.ofEpochMilli(1714867200002L));
    db.insertMember(pending);
    db.insertMember(active);

    // Both rows read back exactly as written.
    assertEquals(db.findMember(organization.id(), pending.userId()).orElseThrow(), pending);
    assertEquals(db.findMember(organization.id(), active.userId()).orElseThrow(), active);
    assertEquals(Set.copyOf(db.listMembers(organization.id())), Set.of(pending, active));

    // Deleting one member leaves the other.
    db.deleteMember(organization.id(), pending.userId());
    assertTrue(db.findMember(organization.id(), pending.userId()).isEmpty());
    assertEquals(db.listMembers(organization.id()), List.of(active));
  }

  @Test
  public void insertMember_duplicate() {
    // Use case: A user can only be a member of an organization once.
    Organization organization = insertOrganization("once", "Once");
    UUID userId = UUID.randomUUID();
    insertMember(organization, userId, Role.OWNER, MembershipState.ACTIVE);

    RuntimeException e = expectThrows(RuntimeException.class, () -> insertMember(organization, userId, Role.CONTRIBUTOR, MembershipState.PENDING));
    assertTrue(e.getMessage().contains("members_pkey"), e.getMessage());
  }

  @Test
  public void insertMember_unknownOrganization() {
    // Use case: A member cannot be added to an organization that does not exist.
    Organization missing = new Organization(UUID.randomUUID(), "missing", "Missing", Instant.ofEpochMilli(1L));

    RuntimeException e = expectThrows(RuntimeException.class, () -> insertMember(missing, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE));
    assertTrue(e.getMessage().contains("members_organization_id_fkey"), e.getMessage());
  }

  @Test
  public void insertOrganization_allFields() {
    // Use case: An organization round-trips with every field and is found by its id and by its cloud id.
    Organization organization = new Organization(UUID.randomUUID(), "acme", "Acme, Inc.", Instant.ofEpochMilli(1714867200000L));
    db.insertOrganization(organization);

    assertEquals(db.findOrganization(organization.id()).orElseThrow(), organization);
    assertEquals(db.findOrganizationByCloudId("acme").orElseThrow(), organization);
  }

  @Test
  public void insertOrganization_duplicateCloudId() {
    // Use case: The database rejects a second organization with a cloud id that is already used.
    insertOrganization("taken", "First");

    RuntimeException e = expectThrows(RuntimeException.class, () -> insertOrganization("taken", "Second"));
    assertTrue(e.getMessage().contains("organizations_cloud_id_key"), e.getMessage());
  }

  @Test
  public void insertOrganization_duplicateName() {
    // Use case: Two organizations can share a name because only the cloud id is unique.
    Organization first = insertOrganization("first", "Same Name");
    Organization second = insertOrganization("second", "Same Name");

    assertEquals(db.findOrganization(first.id()).orElseThrow().name(), "Same Name");
    assertEquals(db.findOrganization(second.id()).orElseThrow().name(), "Same Name");
  }

  @Test
  public void listOrganizationsForUser() {
    // Use case: A user's organizations are listed for active and pending memberships, in name order, without the
    // organizations of other users.
    UUID userId = UUID.randomUUID();
    Organization zebra = insertOrganization("zebra", "Zebra");
    Organization apple = insertOrganization("apple", "Apple");
    Organization notMine = insertOrganization("not-mine", "Not Mine");
    insertMember(zebra, userId, Role.OWNER, MembershipState.ACTIVE);
    insertMember(apple, userId, Role.CONTRIBUTOR, MembershipState.PENDING);
    insertMember(notMine, UUID.randomUUID(), Role.OWNER, MembershipState.ACTIVE);

    assertEquals(db.listOrganizationsForUser(userId), List.of(apple, zebra));
    assertTrue(db.listOrganizationsForUser(UUID.randomUUID()).isEmpty());
  }

  @Test
  public void deploymentAPIKey() {
    // Use case: The API key of a deployment is stored once. A second key does not replace the first, and a deployment
    // that does not exist stores nothing.
    Organization organization = insertOrganization("keys", "Keys");
    assertTrue(db.findDeploymentAPIKey(organization.id()).isEmpty());
    assertFalse(db.initializeDeploymentAPIKey(organization.id(), "first"));

    // A new deployment has no key.
    insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    assertTrue(db.findDeploymentAPIKey(organization.id()).isEmpty());

    // The first key is kept.
    assertTrue(db.initializeDeploymentAPIKey(organization.id(), "first"));
    assertFalse(db.initializeDeploymentAPIKey(organization.id(), "second"));
    assertEquals(db.findDeploymentAPIKey(organization.id()).orElseThrow(), "first");
  }

  @Test
  public void migrations() throws SQLException {
    // Use case: Starting the app applies the SQL migrations and records each one in the versions table.
    List<String> versions = new ArrayList<>();
    try (Connection c = connection(); Statement s = c.createStatement(); ResultSet rs = s.executeQuery("SELECT version FROM versions ORDER BY version")) {
      while (rs.next()) {
        versions.add(rs.getString(1));
      }
    }

    assertEquals(versions, List.of("0.1.0", "0.2.0", "0.3.0"));
  }

  @Test
  public void updateMemberRole() {
    // Use case: Changing a member's role changes only that member.
    Organization organization = insertOrganization("roles", "Roles");
    Member target = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.ACTIVE);
    Member bystander = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.ACTIVE);

    db.updateMemberRole(organization.id(), target.userId(), Role.OWNER);

    assertEquals(db.findMember(organization.id(), target.userId()).orElseThrow().role(), Role.OWNER);
    assertEquals(db.findMember(organization.id(), bystander.userId()).orElseThrow(), bystander);
  }

  @Test
  public void updateMemberState() {
    // Use case: Changing a member's state stores the new state and the join time, and changes only that member.
    Organization organization = insertOrganization("states", "States");
    Member target = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.PENDING);
    Member bystander = insertMember(organization, UUID.randomUUID(), Role.CONTRIBUTOR, MembershipState.PENDING);

    db.updateMemberState(organization.id(), target.userId(), MembershipState.ACTIVE, Instant.ofEpochMilli(99L));

    Member after = db.findMember(organization.id(), target.userId()).orElseThrow();
    assertEquals(after.state(), MembershipState.ACTIVE);
    assertEquals(after.joinedAt(), Instant.ofEpochMilli(99L));
    assertEquals(db.findMember(organization.id(), bystander.userId()).orElseThrow(), bystander);
  }

  @Test
  public void updateOrganizationName() {
    // Use case: Renaming an organization changes only its name, and only for that organization.
    Organization organization = insertOrganization("rename", "Old Name");
    Organization bystander = insertOrganization("bystander", "Bystander");

    db.updateOrganizationName(organization.id(), "New Name");

    assertEquals(db.findOrganization(organization.id()).orElseThrow(), new Organization(organization.id(), "rename", "New Name", organization.createdAt()));
    assertEquals(db.findOrganization(bystander.id()).orElseThrow(), bystander);
  }
}
