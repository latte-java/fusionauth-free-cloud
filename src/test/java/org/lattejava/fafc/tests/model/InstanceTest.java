/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.model;

import module java.base;
import module org.lattejava.fafc;
import module org.testng;

import static org.testng.Assert.*;

@Test
public class InstanceTest {
  private static final String DURABLE_ID = "q7x2m4k9q7x2m4k9q7x2m4k9q7x2m4k9";

  @DataProvider
  public Object[][] invalid() {
    return new Object[][]{
        {null, DURABLE_ID, "The cloud id [null] is not a DNS label"},
        {"", DURABLE_ID, "The cloud id [] is not a DNS label"},
        {"Acme", DURABLE_ID, "The cloud id [Acme] is not a DNS label"},
        {"-acme", DURABLE_ID, "The cloud id [-acme] is not a DNS label"},
        {"acme-", DURABLE_ID, "The cloud id [acme-] is not a DNS label"},
        {"acme.example", DURABLE_ID, "The cloud id [acme.example] is not a DNS label"},
        {"acme\"; DROP DATABASE postgres; --", DURABLE_ID, "The cloud id [acme\"; DROP DATABASE postgres; --] is not a DNS label"},
        {"a".repeat(64), DURABLE_ID, "The cloud id [" + "a".repeat(64) + "] is not a DNS label"},
        {"acme", null, "The durable id [null] is not 32 lowercase letters and digits"},
        {"acme", "", "The durable id [] is not 32 lowercase letters and digits"},
        {"acme", DURABLE_ID.substring(1), "The durable id [" + DURABLE_ID.substring(1) + "] is not 32 lowercase letters and digits"},
        {"acme", DURABLE_ID + "a", "The durable id [" + DURABLE_ID + "a] is not 32 lowercase letters and digits"},
        {"acme", DURABLE_ID.toUpperCase(Locale.ROOT), "The durable id [" + DURABLE_ID.toUpperCase(Locale.ROOT) + "] is not 32 lowercase letters and digits"},
        {"acme", DURABLE_ID.substring(1) + "\"", "The durable id [" + DURABLE_ID.substring(1) + "\"] is not 32 lowercase letters and digits"},
        {"acme", DURABLE_ID.substring(1) + "-", "The durable id [" + DURABLE_ID.substring(1) + "-] is not 32 lowercase letters and digits"}
    };
  }

  @Test(dataProvider = "invalid")
  public void invalid(String cloudId, String durableId, String message) {
    // Use case: An instance cannot be made with an id that would be unsafe in a SQL statement, a manifest, or a DNS
    // name.
    IllegalArgumentException e = expectThrows(IllegalArgumentException.class, () -> new Instance(cloudId, durableId));
    assertEquals(e.getMessage(), message);
  }

  @Test
  public void names() {
    // Use case: Only the cloud name uses the cloud id. Every other name of an instance uses the durable id.
    Instance instance = new Instance("acme", DURABLE_ID);
    assertEquals(instance.cloudHost(), "acme.fusionauth-free.cloud");
    assertEquals(instance.databaseName(), "fa_" + DURABLE_ID);
    assertEquals(instance.durableHost(), DURABLE_ID + ".durable.fusionauth-free.cloud");
    assertEquals(instance.namespace(), "fa-" + DURABLE_ID);
    assertEquals(instance.originHost(), DURABLE_ID + ".origin.fusionauth-free.cloud");
  }

  @Test
  public void newDurableId() {
    // Use case: A new durable id has the form an instance accepts, and no two are the same.
    Set<String> ids = new HashSet<>();
    for (int i = 0; i < 1_000; i++) {
      String id = Instance.newDurableId();
      assertEquals(new Instance("acme", id).durableId(), id);
      assertTrue(ids.add(id), id);
    }
  }

  @DataProvider
  public Object[][] valid() {
    return new Object[][]{
        {"a"},
        {"a1"},
        {"1a"},
        {"acme-corp"},
        {"a".repeat(63)}
    };
  }

  @Test(dataProvider = "valid")
  public void valid(String cloudId) {
    // Use case: Any DNS label is accepted as a cloud id, up to the longest a label can be.
    assertEquals(new Instance(cloudId, DURABLE_ID).cloudId(), cloudId);
  }
}
