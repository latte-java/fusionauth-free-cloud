/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.service;

import module java.base;
import module org.lattejava.fafc;
import module org.testng;

import static org.testng.Assert.*;

@Test
public class APIKeyCipherTest {
  private static final String KEY = "MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWY=";
  private static final String OTHER_KEY = "ZmVkY2JhOTg3NjU0MzIxMGZlZGNiYTk4NzY1NDMyMTA=";

  @DataProvider
  public Object[][] badKeys() {
    return new Object[][]{
        {"", "The API key encryption key is [0] bytes and must be [32]"},
        {"not base64!", "The API key encryption key is not Base64"},
        {"MDEyMzQ1Njc4OWFiY2RlZg==", "The API key encryption key is [16] bytes and must be [32]"},
        {"MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWYw", "The API key encryption key is [33] bytes and must be [32]"}
    };
  }

  @Test(dataProvider = "badKeys")
  public void badKey(String key, String expectedMessage) {
    // Use case: A key that is not Base64, or is not the length of an AES-256 key, is rejected. The message does not
    // hold the key.
    IllegalArgumentException e = expectThrows(IllegalArgumentException.class, () -> new APIKeyCipher(key));
    assertEquals(e.getMessage(), expectedMessage);
  }

  @Test
  public void decrypt_notTheStoredValue() {
    // Use case: A stored value that was changed, belongs to another organization, was encrypted with another key, or
    // is not a stored value at all is rejected with an error that names the organization and not the value.
    UUID organizationId = UUID.randomUUID();
    APIKeyCipher cipher = new APIKeyCipher(KEY);
    String stored = cipher.encrypt(organizationId, "the-api-key");
    byte[] changed = Base64.getDecoder().decode(stored);
    changed[changed.length - 1] ^= 1;
    String message = "Unable to decrypt the API key of the organization [{{id}}]";

    for (String value : List.of(Base64.getEncoder().encodeToString(changed), "not base64!", "", "QQ==")) {
      ProvisioningException e = expectThrows(ProvisioningException.class, () -> cipher.decrypt(organizationId, value));
      assertEquals(e.getMessage(), message.replace("{{id}}", organizationId.toString()));
    }

    UUID other = UUID.randomUUID();
    ProvisioningException e = expectThrows(ProvisioningException.class, () -> cipher.decrypt(other, stored));
    assertEquals(e.getMessage(), message.replace("{{id}}", other.toString()));
    e = expectThrows(ProvisioningException.class, () -> new APIKeyCipher(OTHER_KEY).decrypt(organizationId, stored));
    assertEquals(e.getMessage(), message.replace("{{id}}", organizationId.toString()));
  }

  @Test
  public void roundTrip() {
    // Use case: An encrypted API key decrypts to the same key for the same organization. Encrypting the same key
    // twice gives two different stored values, and neither holds the key.
    UUID organizationId = UUID.randomUUID();
    APIKeyCipher cipher = new APIKeyCipher(KEY);
    String first = cipher.encrypt(organizationId, "the-api-key-äö");
    String second = cipher.encrypt(organizationId, "the-api-key-äö");

    assertNotEquals(first, second);
    assertFalse(new String(Base64.getDecoder().decode(first), StandardCharsets.ISO_8859_1).contains("the-api-key"));
    assertEquals(cipher.decrypt(organizationId, first), "the-api-key-äö");
    assertEquals(new APIKeyCipher(KEY).decrypt(organizationId, second), "the-api-key-äö");
  }
}
