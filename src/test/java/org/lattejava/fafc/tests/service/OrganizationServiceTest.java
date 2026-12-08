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
public class OrganizationServiceTest extends BaseTest {
  private static final User CREATOR = new User(UUID.fromString("aa000000-0000-0000-0000-000000000001"), "creator@example.com");
  private OrganizationService service;

  @BeforeClass
  public void beforeClass() {
    service = Services.organizationService();
  }

  @Test
  public void create() {
    // Use case: Creating an organization stores it with a new id and creation time, and makes the creator its
    // active owner.
    Instant before = Instant.now().truncatedTo(ChronoUnit.MILLIS);
    Organization created = service.create(new Organization(null, "acme", "Acme, Inc.", null), CREATOR);

    // The returned organization has the server-assigned fields.
    assertNotNull(created.id());
    assertEquals(created.cloudId(), "acme");
    assertEquals(created.name(), "Acme, Inc.");
    assertFalse(created.createdAt().isBefore(before));

    // The stored organization is exactly what was returned.
    assertEquals(db.findOrganization(created.id()).orElseThrow(), created);

    // The creator is the only member.
    Member owner = new Member(created.id(), CREATOR.userId(), Role.OWNER, MembershipState.ACTIVE, null, null, created.createdAt());
    assertEquals(db.listMembers(created.id()), List.of(owner));
  }

  @Test
  public void create_duplicateCloudId() {
    // Use case: A cloud id that another organization holds is rejected, whatever its case, and nothing is stored.
    Organization existing = service.create(new Organization(null, "taken", "First", null), CREATOR);

    ValidationException e = expectThrows(ValidationException.class, () -> service.create(new Organization(null, " TAKEN ", "Second", null), CREATOR));
    assertFieldError(e.errors(), "cloudId", "[duplicate]cloudId", "The cloud id [taken] is already taken.");
    assertEquals(db.listOrganizationsForUser(CREATOR.userId()), List.of(existing));
  }

  @Test
  public void create_duplicateName() {
    // Use case: Two organizations can be created with the same name.
    Organization first = service.create(new Organization(null, "first", "Same Name", null), CREATOR);
    Organization second = service.create(new Organization(null, "second", "Same Name", null), CREATOR);

    assertNotEquals(first.id(), second.id());
    assertEquals(db.listOrganizationsForUser(CREATOR.userId()).size(), 2);
  }

  @Test(dataProvider = "invalidOrganizations")
  public void create_invalid(String cloudId, String name, String field, String code, String message) {
    // Use case: An organization that breaks a validation rule is rejected with that rule's error and nothing is
    // stored.
    ValidationException e = expectThrows(ValidationException.class, () -> service.create(new Organization(null, cloudId, name, null), CREATOR));

    assertFieldError(e.errors(), field, code, message);
    assertEquals(e.getMessage(), "Validation failed with [1] errors");
    assertTrue(db.listOrganizationsForUser(CREATOR.userId()).isEmpty());
  }

  @Test
  public void create_normalizes() {
    // Use case: The cloud id is trimmed and lowercased and the name is trimmed before they are validated and stored.
    Organization created = service.create(new Organization(null, "  AcMe-1  ", "  Acme  ", null), CREATOR);

    Organization stored = db.findOrganization(created.id()).orElseThrow();
    assertEquals(stored.cloudId(), "acme-1");
    assertEquals(stored.name(), "Acme");
  }

  @Test
  public void create_null() {
    // Use case: A missing organization is rejected with a general error.
    ValidationException e = expectThrows(ValidationException.class, () -> service.create(null, CREATOR));
    assertGeneralError(e.errors(), "[null]organization", "An organization is required.");
  }

  @Test(dataProvider = "validOrganizations")
  public void create_valid(String cloudId, String name) {
    // Use case: Cloud ids and names at the edges of the rules are accepted and stored as given.
    Organization created = service.create(new Organization(null, cloudId, name, null), CREATOR);

    Organization stored = db.findOrganization(created.id()).orElseThrow();
    assertEquals(stored.cloudId(), cloudId);
    assertEquals(stored.name(), name);
  }

  @Test
  public void delete() {
    // Use case: Deleting an organization removes it and its memberships, and leaves other organizations in place.
    Organization doomed = service.create(new Organization(null, "doomed", "Doomed", null), CREATOR);
    Organization kept = service.create(new Organization(null, "kept", "Kept", null), CREATOR);

    service.delete(doomed);

    assertTrue(service.findById(doomed.id()).isEmpty());
    assertTrue(db.listMembers(doomed.id()).isEmpty());
    assertEquals(db.listOrganizationsForUser(CREATOR.userId()).stream().map(Organization::id).toList(), List.of(kept.id()));
  }

  @Test
  public void find() {
    // Use case: An organization is found by its id and by its cloud id in any case, and unknown or missing values
    // return empty.
    Organization organization = insertOrganization("findme", "Find Me");

    assertEquals(service.findById(organization.id()).orElseThrow(), organization);
    assertEquals(service.findByCloudId("findme").orElseThrow(), organization);
    assertEquals(service.findByCloudId("  FindMe ").orElseThrow(), organization);
    assertTrue(service.findById(UUID.randomUUID()).isEmpty());
    assertTrue(service.findByCloudId("unknown").isEmpty());
    assertTrue(service.findByCloudId(null).isEmpty());
  }

  @DataProvider
  public Object[][] invalidNames() {
    return new Object[][]{
        {null, "[blank]name", "A name is required."},
        {"", "[blank]name", "A name is required."},
        {"   ", "[blank]name", "A name is required."},
        {"n".repeat(101), "[tooLong]name", "The name is [101] characters long. Names must be [100] characters or fewer."}
    };
  }

  @DataProvider
  public Object[][] invalidOrganizations() {
    return new Object[][]{
        // Required cloud id
        {null, "Acme", "cloudId", "[blank]cloudId", "A cloud id is required."},
        {"", "Acme", "cloudId", "[blank]cloudId", "A cloud id is required."},
        {"   ", "Acme", "cloudId", "[blank]cloudId", "A cloud id is required."},

        // Cloud id characters
        {"ac_me", "Acme", "cloudId", "[invalidCharacters]cloudId", "The cloud id [ac_me] is not valid. Use lowercase letters, numbers, and hyphens only."},
        {"ac.me", "Acme", "cloudId", "[invalidCharacters]cloudId", "The cloud id [ac.me] is not valid. Use lowercase letters, numbers, and hyphens only."},
        {"ac me", "Acme", "cloudId", "[invalidCharacters]cloudId", "The cloud id [ac me] is not valid. Use lowercase letters, numbers, and hyphens only."},
        {"acmé", "Acme", "cloudId", "[invalidCharacters]cloudId", "The cloud id [acmé] is not valid. Use lowercase letters, numbers, and hyphens only."},

        // Cloud id start and end
        {"1acme", "Acme", "cloudId", "[invalidStart]cloudId", "The cloud id [1acme] must start with a letter."},
        {"-acme", "Acme", "cloudId", "[invalidStart]cloudId", "The cloud id [-acme] must start with a letter."},
        {"acme-", "Acme", "cloudId", "[invalidEnd]cloudId", "The cloud id [acme-] must end with a letter or number."},

        // Cloud id length
        {"ab", "Acme", "cloudId", "[tooShort]cloudId", "The cloud id is [2] characters long. Cloud ids must be [3] characters or more."},
        {"a".repeat(31), "Acme", "cloudId", "[tooLong]cloudId", "The cloud id is [31] characters long. Cloud ids must be [30] characters or fewer."},

        // Reserved cloud ids
        {"durable", "Acme", "cloudId", "[reserved]cloudId", "The cloud id [durable] is reserved."},
        {"origin", "Acme", "cloudId", "[reserved]cloudId", "The cloud id [origin] is reserved."},
        {"ORIGIN", "Acme", "cloudId", "[reserved]cloudId", "The cloud id [origin] is reserved."},
        {"account", "Acme", "cloudId", "[reserved]cloudId", "The cloud id [account] is reserved."},
        {"www", "Acme", "cloudId", "[reserved]cloudId", "The cloud id [www] is reserved."},

        // Name
        {"acme", null, "name", "[blank]name", "A name is required."},
        {"acme", "", "name", "[blank]name", "A name is required."},
        {"acme", "   ", "name", "[blank]name", "A name is required."},
        {"acme", "n".repeat(101), "name", "[tooLong]name", "The name is [101] characters long. Names must be [100] characters or fewer."}
    };
  }

  @Test
  public void listForUser() {
    // Use case: A user sees the organizations they belong to, in name order, and not the organizations of others.
    User other = new User(UUID.randomUUID(), "other@example.com");
    Organization zebra = service.create(new Organization(null, "zebra", "Zebra", null), CREATOR);
    Organization apple = service.create(new Organization(null, "apple", "Apple", null), CREATOR);
    service.create(new Organization(null, "theirs", "Theirs", null), other);

    assertEquals(service.listForUser(CREATOR).stream().map(Organization::id).toList(), List.of(apple.id(), zebra.id()));
    assertTrue(service.listForUser(new User(UUID.randomUUID(), "nobody@example.com")).isEmpty());
  }

  @Test
  public void updateName() {
    // Use case: Renaming an organization stores the trimmed name and leaves the cloud id alone.
    Organization organization = insertOrganization("rename", "Old Name");

    service.updateName(organization, "  New Name  ");

    assertEquals(db.findOrganization(organization.id()).orElseThrow(), new Organization(organization.id(), "rename", "New Name", organization.createdAt()));
  }

  @Test(dataProvider = "invalidNames")
  public void updateName_invalid(String name, String code, String message) {
    // Use case: A name that breaks a validation rule is rejected with that rule's error and the stored name is kept.
    Organization organization = insertOrganization("rename", "Old Name");

    ValidationException e = expectThrows(ValidationException.class, () -> service.updateName(organization, name));

    assertFieldError(e.errors(), "name", code, message);
    assertEquals(db.findOrganization(organization.id()).orElseThrow(), organization);
  }

  @Test
  public void updateName_maxLength() {
    // Use case: A name at the length limit is accepted.
    Organization organization = insertOrganization("rename", "Old Name");
    String name = "n".repeat(100);

    service.updateName(organization, name);

    assertEquals(db.findOrganization(organization.id()).orElseThrow().name(), name);
  }

  @DataProvider
  public Object[][] validOrganizations() {
    return new Object[][]{
        {"abc", "A"},
        {"a".repeat(30), "n".repeat(100)},
        {"a-1", "Acme"},
        {"a1b2c3", "Ünïcödé Örg"},
        {"my-cloud-id", "Acme"},
        {"durable2", "Acme"}
    };
  }
}
