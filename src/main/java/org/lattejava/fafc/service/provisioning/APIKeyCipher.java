/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module java.base;

/**
 * Encrypts the API keys of the instances for the account database, with AES-256-GCM. A stored value is the Base64 of a
 * random nonce followed by the cipher text.
 *
 * <p>Each value is bound to the id of its organization. A value that is copied to the row of another organization does
 * not decrypt there.
 */
public class APIKeyCipher {
  public static final int KEY_BYTES = 32;
  private static final int NONCE_BYTES = 12;
  private static final SecureRandom RANDOM = new SecureRandom();
  private static final int TAG_BITS = 128;
  private final SecretKey key;

  /**
   * @param encodedKey The encryption key: 32 bytes as Base64.
   * @throws IllegalArgumentException If the key is not Base64, or is not 32 bytes.
   */
  public APIKeyCipher(String encodedKey) {
    byte[] bytes;
    try {
      bytes = Base64.getDecoder().decode(encodedKey.trim());
    } catch (IllegalArgumentException e) {
      throw new IllegalArgumentException("The API key encryption key is not Base64", e);
    }

    if (bytes.length != KEY_BYTES) {
      throw new IllegalArgumentException("The API key encryption key is [" + bytes.length + "] bytes and must be [" + KEY_BYTES + "]");
    }

    this.key = new SecretKeySpec(bytes, "AES");
  }

  /**
   * @param organizationId The organization that the value was encrypted for.
   * @param stored         A value that {@link #encrypt(UUID, String)} returned.
   * @return The API key.
   * @throws ProvisioningException If the value was not encrypted with this key for this organization, or was changed.
   */
  public String decrypt(UUID organizationId, String stored) {
    try {
      byte[] bytes = Base64.getDecoder().decode(stored);
      if (bytes.length <= NONCE_BYTES) {
        throw new GeneralSecurityException("The value is too short");
      }

      Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
      cipher.init(Cipher.DECRYPT_MODE, key, new GCMParameterSpec(TAG_BITS, bytes, 0, NONCE_BYTES));
      cipher.updateAAD(organizationId.toString().getBytes(StandardCharsets.UTF_8));
      return new String(cipher.doFinal(bytes, NONCE_BYTES, bytes.length - NONCE_BYTES), StandardCharsets.UTF_8);
    } catch (GeneralSecurityException | IllegalArgumentException e) {
      throw new ProvisioningException("Unable to decrypt the API key of the organization [" + organizationId + "]", e);
    }
  }

  /**
   * @param organizationId The organization that owns the API key.
   * @param apiKey         The API key.
   * @return The value to store. It differs on every call, because the nonce is random.
   */
  public String encrypt(UUID organizationId, String apiKey) {
    try {
      byte[] nonce = new byte[NONCE_BYTES];
      RANDOM.nextBytes(nonce);

      Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
      cipher.init(Cipher.ENCRYPT_MODE, key, new GCMParameterSpec(TAG_BITS, nonce));
      cipher.updateAAD(organizationId.toString().getBytes(StandardCharsets.UTF_8));
      byte[] encrypted = cipher.doFinal(apiKey.getBytes(StandardCharsets.UTF_8));

      byte[] stored = new byte[NONCE_BYTES + encrypted.length];
      System.arraycopy(nonce, 0, stored, 0, NONCE_BYTES);
      System.arraycopy(encrypted, 0, stored, NONCE_BYTES, encrypted.length);
      return Base64.getEncoder().encodeToString(stored);
    } catch (GeneralSecurityException e) {
      throw new IllegalStateException("Unable to encrypt an API key", e);
    }
  }
}
