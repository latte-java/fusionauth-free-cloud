/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module java.base;

/**
 * The login of one instance to the email relay, and who its email is from. The kickstart file sets these as the email
 * settings of the instance.
 *
 * @param host       The name of the relay inside the cluster.
 * @param username   The durable id of the instance.
 * @param password   The password of the login.
 * @param sender     The only address that the relay lets the instance send from.
 * @param senderName The name shown beside that address.
 */
public record SMTPLogin(String host, String username, String password, String sender, String senderName) {
  private static final SecureRandom RANDOM = new SecureRandom();
  private static final int SALT_BYTES = 16;

  /**
   * Hashes a password in the form that the relay's Dovecot reads: {@code {SSHA256}} followed by the Base64 of the
   * SHA-256 of the password and a random salt, then the salt.
   *
   * @param password The password.
   * @return The hash. It differs on every call, because the salt is random.
   */
  public static String hash(String password) {
    byte[] salt = new byte[SALT_BYTES];
    RANDOM.nextBytes(salt);

    try {
      MessageDigest digest = MessageDigest.getInstance("SHA-256");
      digest.update(password.getBytes(StandardCharsets.UTF_8));
      digest.update(salt);
      byte[] hash = digest.digest();

      byte[] stored = new byte[hash.length + SALT_BYTES];
      System.arraycopy(hash, 0, stored, 0, hash.length);
      System.arraycopy(salt, 0, stored, hash.length, SALT_BYTES);
      return "{SSHA256}" + Base64.getEncoder().encodeToString(stored);
    } catch (NoSuchAlgorithmException e) {
      throw new IllegalStateException(e);
    }
  }

  /**
   * Leaves out the password.
   */
  @Override
  public String toString() {
    return "SMTPLogin[host=[" + host + "], username=[" + username + "], sender=[" + sender + "]]";
  }
}
