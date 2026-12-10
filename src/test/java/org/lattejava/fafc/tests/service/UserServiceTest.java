/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.service;

import module java.base;
import module org.lattejava.fafc;
import module org.testng;

import java.nio.file.Files;

import org.lattejava.fafc.tests.*;
import org.lattejava.web.Configuration;

import static org.testng.Assert.*;

/**
 * Reads the users of the local FusionAuth.
 */
@Test
public class UserServiceTest extends BaseTest {
  private static UserService service(String apiKey) throws IOException {
    Properties properties = new Properties();
    properties.setProperty("fusionauth.issuer", main.config.get("fusionauth.issuer") + "/");
    if (apiKey != null) {
      properties.setProperty("fusionauth.apiKey", apiKey);
    }

    Path file = Files.createTempFile("users", ".properties");
    try (Writer writer = Files.newBufferedWriter(file)) {
      properties.store(writer, null);
    }

    UserService service = new UserService(new Configuration(file));
    Files.delete(file);
    return service;
  }

  @Test
  public void emails() throws Exception {
    // Use case: The emails of users are read from FusionAuth by user id. A user that FusionAuth does not know, and a
    // repeated id, change nothing, and no ids means no request and no emails.
    UUID adminId = login("admin@fusionauth.io");
    oidc.logout();
    UUID testId = login("test@fusionauth.io");
    UserService service = Services.userService();

    assertEquals(service.emails(List.of(testId, UUID.randomUUID(), adminId, testId)), Map.of(
        adminId, "admin@fusionauth.io",
        testId, "test@fusionauth.io"
    ));
    assertEquals(service.emails(List.of(UUID.randomUUID())), Map.of());
    assertEquals(service.emails(List.of()), Map.of());
  }

  @Test(dataProvider = "badKeys")
  public void emails_badKey(String apiKey) throws Exception {
    // Use case: Without an API key, or with one that FusionAuth refuses, no emails are read and nothing is thrown.
    UUID testId = login("test@fusionauth.io");
    UserService service = service(apiKey);
    try {
      assertEquals(service.emails(List.of(testId)), Map.of());
    } finally {
      service.close();
    }
  }

  @Test
  public void emails_manyUsers() throws Exception {
    // Use case: More users than one search holds are read with several searches, and a known user in any of them is
    // found.
    UUID testId = login("test@fusionauth.io");
    List<UUID> ids = new ArrayList<>();
    for (int i = 0; i < 450; i++) {
      ids.add(UUID.randomUUID());
    }

    ids.add(testId);
    assertEquals(Services.userService().emails(ids), Map.of(testId, "test@fusionauth.io"));
  }

  @DataProvider
  public Object[][] badKeys() {
    return new Object[][]{
        {null},
        {""},
        {"  "},
        {"not-the-api-key"}
    };
  }
}
