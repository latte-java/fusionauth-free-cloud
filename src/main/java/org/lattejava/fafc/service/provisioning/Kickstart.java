/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module java.base;

/**
 * The values of one instance for the kickstart file, which FusionAuth runs when it first starts on an empty database.
 *
 * @param adminEmail   The email of the first admin of the instance.
 * @param apiKey       The API key that the file creates in the instance.
 * @param clientId     The id of the instance's application in the account FusionAuth.
 * @param clientSecret The client secret of that application.
 * @param licenseKey   The FusionAuth license key that the file activates. Null leaves the instance without a license.
 * @param smtp         The instance's login to the email relay. Null leaves the instance without email settings.
 */
public record Kickstart(String adminEmail, String apiKey, UUID clientId, String clientSecret, String licenseKey, SMTPLogin smtp) {
  /**
   * Leaves out the API key, the client secret, the license key and the relay password.
   */
  @Override
  public String toString() {
    return "Kickstart[adminEmail=[" + adminEmail + "], clientId=[" + clientId + "]]";
  }
}
