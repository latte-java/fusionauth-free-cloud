/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.service;

import module java.base;
import module org.lattejava.fafc;
import module org.testng;

import java.nio.file.Files;

import org.lattejava.web.Configuration;

import static org.testng.Assert.*;

@Test
public class ProvisioningSettingsTest {
  private static final Map<String, String> REQUIRED = Map.ofEntries(
      Map.entry("fusionauth.apiKey", "account-api-key"),
      Map.entry("fusionauth.issuer", "https://auth.example.com"),
      Map.entry("provisioning.aws.region", "us-east-2"),
      Map.entry("provisioning.cloudfront.connectionGroupId", "cg_test"),
      Map.entry("provisioning.cloudfront.distributionId", "dist_test"),
      Map.entry("provisioning.database.url", "jdbc:postgresql://db.example.com:5432/postgres?sslmode=require"),
      Map.entry("provisioning.fusionauth.image", "registry.example.com/fusionauth/fusionauth-app:1.70.1"),
      Map.entry("provisioning.kubernetes.cluster", "fafc"),
      Map.entry("provisioning.kubernetes.url", "https://cluster.example.com"),
      Map.entry("provisioning.route53.zoneId", "Z0123456789TEST")
  );
  private static final Map<String, String> SECRET = Map.of(
      "provisioning.apiKey.secretARN", "arn:aws:secretsmanager:us-east-2:123456789012:secret:api-key",
      "provisioning.database.secretARN", "arn:aws:secretsmanager:us-east-2:123456789012:secret:admin"
  );

  // Builds the settings from the required values, the two secrets, and the given changes. A null value
  // removes a setting.
  private static ProvisioningSettings settings(Map<String, String> changes) throws IOException {
    Properties properties = new Properties();
    properties.setProperty("provisioning.enabled", "true");
    properties.putAll(REQUIRED);
    properties.putAll(SECRET);
    changes.forEach((name, value) -> {
      if (value == null) {
        properties.remove(name);
      } else {
        properties.setProperty(name, value);
      }
    });

    Path file = Files.createTempFile("provisioning", ".properties");
    try (Writer writer = Files.newBufferedWriter(file)) {
      properties.store(writer, null);
      return ProvisioningSettings.from(new Configuration(file));
    } finally {
      Files.delete(file);
    }
  }

  @DataProvider
  public Object[][] adminLogins() {
    String missing = "Missing required configuration settings [provisioning.database.secretARN, or both provisioning.database.username and provisioning.database.password]";
    Map<String, String> none = new HashMap<>();
    none.put("provisioning.database.secretARN", null);
    Map<String, String> usernameOnly = new HashMap<>(none);
    usernameOnly.put("provisioning.database.username", "admin");
    Map<String, String> passwordOnly = new HashMap<>(none);
    passwordOnly.put("provisioning.database.password", "secret");
    Map<String, String> both = new HashMap<>(usernameOnly);
    both.put("provisioning.database.password", "secret");

    return new Object[][]{
        {Map.of(), null},
        {both, null},
        {none, missing},
        {usernameOnly, missing},
        {passwordOnly, missing}
    };
  }

  @Test(dataProvider = "adminLogins")
  public void adminLogin(Map<String, String> changes, String expectedMessage) throws IOException {
    // Use case: The admin login must come from a secret, or from a username and a password together.
    if (expectedMessage == null) {
      assertTrue(settings(changes).enabled());
    } else {
      IllegalStateException e = expectThrows(IllegalStateException.class, () -> settings(changes));
      assertEquals(e.getMessage(), expectedMessage);
    }
  }

  @Test(dataProvider = "apiKeyEncryptionKeys")
  public void apiKeyEncryptionKey(Map<String, String> changes, String expectedMessage) throws IOException {
    // Use case: The key that encrypts the API keys of the instances must come from a secret or from a setting.
    if (expectedMessage == null) {
      assertTrue(settings(changes).enabled());
    } else {
      IllegalStateException e = expectThrows(IllegalStateException.class, () -> settings(changes));
      assertEquals(e.getMessage(), expectedMessage);
    }
  }

  @DataProvider
  public Object[][] apiKeyEncryptionKeys() {
    Map<String, String> none = new HashMap<>();
    none.put("provisioning.apiKey.secretARN", null);
    Map<String, String> setting = new HashMap<>(none);
    setting.put("provisioning.apiKey.encryptionKey", "MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWY=");

    return new Object[][]{
        {Map.of(), null},
        {setting, null},
        {none, "Missing required configuration settings [provisioning.apiKey.secretARN, or provisioning.apiKey.encryptionKey]"}
    };
  }

  @Test(dataProvider = "badEmailIdentities")
  public void emailIdentityARN_invalid(String value) {
    // Use case: The email identity must be the ARN of an SES identity, because the ARN of each instance's
    // configuration set is made from it.
    IllegalStateException e = expectThrows(IllegalStateException.class, () -> settings(Map.of("provisioning.email.identityARN", value)));
    assertEquals(e.getMessage(), "The configuration setting [provisioning.email.identityARN] is [" + value + "] and must be the ARN of an SES identity");
  }

  @DataProvider
  public Object[][] badEmailIdentities() {
    return new Object[][]{
        {"mail.example.com"},
        {"arn:aws:ses:us-east-2:123456789012:configuration-set/mail"},
        {"arn:aws:ses:us-east-2:123:identity/mail.example.com"},
        {"arn:aws:iam::123456789012:identity/mail.example.com"}
    };
  }

  @Test
  public void defaults() throws IOException {
    // Use case: The required settings are read as given, and every optional setting has a default.
    ProvisioningSettings settings = settings(Map.of());
    assertTrue(settings.enabled());
    assertEquals(settings.accountAPIKey(), "account-api-key");
    assertEquals(settings.accountURL(), "https://auth.example.com");
    assertEquals(settings.apiKeySecretARN(), "arn:aws:secretsmanager:us-east-2:123456789012:secret:api-key");
    assertEquals(settings.awsRegion(), "us-east-2");
    assertEquals(settings.cluster(), "fafc");
    assertEquals(settings.connectionGroupId(), "cg_test");
    assertEquals(settings.databaseSecretARN(), "arn:aws:secretsmanager:us-east-2:123456789012:secret:admin");
    assertEquals(settings.databaseURL(), "jdbc:postgresql://db.example.com:5432/postgres?sslmode=require");
    assertEquals(settings.distributionId(), "dist_test");
    assertEquals(settings.image(), "registry.example.com/fusionauth/fusionauth-app:1.70.1");
    assertEquals(settings.kubernetesURL(), "https://cluster.example.com");
    assertEquals(settings.zoneId(), "Z0123456789TEST");

    // The optional settings.
    assertNull(settings.apiKeyEncryptionKey());
    assertNull(settings.instanceURL());
    assertNull(settings.awsEndpoint());
    assertNull(settings.certificateAuthority());
    assertEquals(settings.claimDuration(), Duration.ofMinutes(2));
    assertEquals(settings.databaseInstanceURL(), settings.databaseURL());
    assertNull(settings.databasePassword());
    assertNull(settings.databaseUsername());
    assertEquals(settings.emailHost(), "smtp.mail-relay.svc.cluster.local");
    assertNull(settings.emailIdentityARN());
    assertNull(settings.gatewayName());
    assertEquals(settings.gatewayNamespace(), "envoy-gateway-system");
    assertNull(settings.licenseKey());
    assertNull(settings.licenseSecretARN());
    assertEquals(settings.pollInterval(), Duration.ofSeconds(2));
    assertEquals(settings.retryInterval(), Duration.ofSeconds(30));
    assertEquals(settings.timeout(), Duration.ofMinutes(15));
    assertEquals(settings.vpcCIDR(), "10.0.0.0/16");
  }

  @Test
  public void disabled() throws IOException {
    // Use case: Provisioning is off unless it is turned on, and then no other setting is needed.
    assertFalse(ProvisioningSettings.from(new Configuration(Path.of("non-existent"))).enabled());

    Map<String, String> off = new HashMap<>();
    off.put("provisioning.enabled", "false");
    REQUIRED.keySet().forEach(name -> off.put(name, null));
    assertFalse(settings(off).enabled());
  }

  @Test(dataProvider = "requiredSettings")
  public void missing(String name, String value) throws IOException {
    // Use case: Turning provisioning on without a required setting, or with a blank one, fails and names the setting.
    Map<String, String> changes = new HashMap<>();
    changes.put(name, value);

    IllegalStateException e = expectThrows(IllegalStateException.class, () -> settings(changes));
    assertEquals(e.getMessage(), "Missing required configuration settings [" + name + "]");
  }

  @Test
  public void optional() throws IOException {
    // Use case: Every optional setting replaces its default, and surrounding spaces are removed.
    ProvisioningSettings settings = settings(Map.ofEntries(
        Map.entry("fusionauth.issuer", "https://auth.example.com/"),
        Map.entry("provisioning.apiKey.encryptionKey", "encryption-key"),
        Map.entry("provisioning.aws.endpoint", "http://localhost:4566"),
        Map.entry("provisioning.instance.url", "http://localhost:9999"),
        Map.entry("provisioning.claimSeconds", "1"),
        Map.entry("provisioning.database.instanceURL", "jdbc:postgresql://db.internal:5432/postgres"),
        Map.entry("provisioning.database.password", "secret"),
        Map.entry("provisioning.database.username", "admin"),
        Map.entry("provisioning.email.host", " smtp.example.com "),
        Map.entry("provisioning.email.identityARN", "arn:aws:ses:us-east-2:123456789012:identity/mail.example.com"),
        Map.entry("provisioning.kubernetes.certificateAuthority", "Q0E="),
        Map.entry("provisioning.kubernetes.gatewayName", " edge "),
        Map.entry("provisioning.kubernetes.gatewayNamespace", "gateways"),
        Map.entry("provisioning.kubernetes.vpcCIDR", "172.16.0.0/12"),
        Map.entry("provisioning.license.key", " license-key "),
        Map.entry("provisioning.license.secretARN", "arn:aws:secretsmanager:us-east-2:123456789012:secret:license"),
        Map.entry("provisioning.pollIntervalMilliseconds", "1"),
        Map.entry("provisioning.retryIntervalMilliseconds", "1"),
        Map.entry("provisioning.timeoutSeconds", "1")
    ));
    assertEquals(settings.accountURL(), "https://auth.example.com");
    assertEquals(settings.apiKeyEncryptionKey(), "encryption-key");
    assertEquals(settings.awsEndpoint(), URI.create("http://localhost:4566"));
    assertEquals(settings.instanceURL(), "http://localhost:9999");
    assertEquals(settings.certificateAuthority(), "Q0E=");
    assertEquals(settings.claimDuration(), Duration.ofSeconds(1));
    assertEquals(settings.databaseInstanceURL(), "jdbc:postgresql://db.internal:5432/postgres");
    assertEquals(settings.databasePassword(), "secret");
    assertEquals(settings.databaseUsername(), "admin");
    assertEquals(settings.emailHost(), "smtp.example.com");
    assertEquals(settings.emailIdentityARN(), "arn:aws:ses:us-east-2:123456789012:identity/mail.example.com");
    assertEquals(settings.gatewayName(), "edge");
    assertEquals(settings.gatewayNamespace(), "gateways");
    assertEquals(settings.licenseKey(), "license-key");
    assertEquals(settings.licenseSecretARN(), "arn:aws:secretsmanager:us-east-2:123456789012:secret:license");
    assertEquals(settings.pollInterval(), Duration.ofMillis(1));
    assertEquals(settings.retryInterval(), Duration.ofMillis(1));
    assertEquals(settings.timeout(), Duration.ofSeconds(1));
    assertEquals(settings.vpcCIDR(), "172.16.0.0/12");

    // The password and the keys are never printed.
    assertFalse(settings.toString().contains("secret"), settings.toString());
    assertFalse(settings.toString().contains("encryption-key"), settings.toString());
    assertFalse(settings.toString().contains("license-key"), settings.toString());
    assertFalse(settings.toString().contains("account-api-key"), settings.toString());
  }

  @DataProvider
  public Object[][] requiredSettings() {
    List<Object[]> rows = new ArrayList<>();
    for (String name : ProvisioningSettings.REQUIRED) {
      rows.add(new Object[]{name, null});
      rows.add(new Object[]{name, "  "});
    }

    return rows.toArray(Object[][]::new);
  }

  @Test
  public void requiredSettings_complete() {
    // Use case: The settings this test supplies are exactly the ones the app requires.
    assertEquals(Set.copyOf(ProvisioningSettings.REQUIRED), REQUIRED.keySet());
  }

  @Test(dataProvider = "times")
  public void time_notPositive(String name, String value) {
    // Use case: A wait or a timeout of zero or less is rejected, because provisioning could then never wait.
    IllegalStateException e = expectThrows(IllegalStateException.class, () -> settings(Map.of(name, value)));
    assertEquals(e.getMessage(), "The configuration setting [" + name + "] is [" + value + "] and must be greater than zero");
  }

  @DataProvider
  public Object[][] times() {
    return new Object[][]{
        {"provisioning.claimSeconds", "0"},
        {"provisioning.claimSeconds", "-1"},
        {"provisioning.pollIntervalMilliseconds", "0"},
        {"provisioning.pollIntervalMilliseconds", "-1"},
        {"provisioning.retryIntervalMilliseconds", "0"},
        {"provisioning.retryIntervalMilliseconds", "-1"},
        {"provisioning.timeoutSeconds", "0"},
        {"provisioning.timeoutSeconds", "-1"}
    };
  }
}
