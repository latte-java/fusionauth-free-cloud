/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module java.base;

import org.lattejava.web.Configuration;

/**
 * The {@code provisioning.*} settings, which say where instances are created. None of them belong in the project's
 * own configuration file, because they name one AWS account.
 *
 * @param accountAPIKey          The API key of the account FusionAuth, which creates the application of each instance
 *                               and registers the members with it.
 * @param accountURL             The address of the account FusionAuth, without a slash at the end. The identity
 *                               provider of each instance points at it.
 * @param apiKeyEncryptionKey    The key that encrypts the stored API keys of the instances, when no secret is named:
 *                               32 bytes as Base64.
 * @param apiKeySecretARN        The Secrets Manager secret that holds that key. Null uses the encryption key setting.
 * @param awsEndpoint            Replaces the endpoint of every AWS service. Only tests set it.
 * @param awsRegion              The region of the cluster, the database, and the admin secret.
 * @param certificateAuthority   The cluster's certificate authority, as EKS reports it: a Base64 encoded PEM file.
 *                               Null uses the JVM's certificate authorities.
 * @param claimDuration          How long an app process keeps its claim on an instance without renewing it. If the
 *                               process stops, another process takes the work over after this long.
 * @param cluster                The name of the EKS cluster, which a login token names.
 * @param connectionGroupId      The CloudFront connection group that tenants join.
 * @param databaseInstanceURL    The JDBC URL that instances use to reach the database server. Each instance uses it
 *                               with its own database name. It is the admin URL unless the app and the instances
 *                               reach the server at different addresses.
 * @param databasePassword       The admin password, when no secret is named.
 * @param databaseSecretARN      The Secrets Manager secret that holds the admin username and password. Null uses the
 *                               username and password settings.
 * @param databaseURL            The JDBC URL of the admin connection.
 * @param databaseUsername       The admin username, when no secret is named.
 * @param distributionId         The CloudFront multi-tenant distribution that tenants are created in.
 * @param emailHost              The name of the email relay inside the cluster, which each instance sends through.
 * @param emailIdentityARN       The SES domain identity that every instance sends from. Null gives the instances no
 *                               email settings, and creates nothing in SES.
 * @param enabled                Whether instances are created at all.
 * @param gatewayName            The gateway that routes to the instances. Null creates no route.
 * @param gatewayNamespace       The namespace of the gateway's pods, the only ones allowed to call an instance.
 * @param image                  The FusionAuth image, with a version tag.
 * @param instanceURL            Replaces the address of every instance in the calls that the app makes to them. Only
 *                               tests set it.
 * @param kubernetesURL          The URL of the cluster's API.
 * @param licenseKey             The FusionAuth license key that every new instance gets, when no secret is named.
 * @param licenseSecretARN       The Secrets Manager secret that holds that key. Null uses the license key setting.
 *                               With neither, instances have no license.
 * @param pollInterval           How long to wait between checks of something that is not ready.
 * @param retryInterval          How often to look for instances whose creation or deletion has stopped, and how long
 *                               to wait before the first new try of one that failed.
 * @param timeout                How long to wait for one thing to become ready.
 * @param vpcCIDR                The address range of the VPC, which instances may reach only for the database.
 * @param zoneId                 The Route 53 hosted zone of the domain.
 */
public record ProvisioningSettings(
    String accountAPIKey,
    String accountURL,
    String apiKeyEncryptionKey,
    String apiKeySecretARN,
    URI awsEndpoint,
    String awsRegion,
    String certificateAuthority,
    Duration claimDuration,
    String cluster,
    String connectionGroupId,
    String databaseInstanceURL,
    String databasePassword,
    String databaseSecretARN,
    String databaseURL,
    String databaseUsername,
    String distributionId,
    String emailHost,
    String emailIdentityARN,
    boolean enabled,
    String gatewayName,
    String gatewayNamespace,
    String image,
    String instanceURL,
    String kubernetesURL,
    String licenseKey,
    String licenseSecretARN,
    Duration pollInterval,
    Duration retryInterval,
    Duration timeout,
    String vpcCIDR,
    String zoneId
) {
  public static final int DEFAULT_CLAIM_SECONDS = 120;
  public static final String DEFAULT_EMAIL_HOST = "smtp.mail-relay.svc.cluster.local";
  public static final String DEFAULT_GATEWAY_NAMESPACE = "envoy-gateway-system";
  public static final int DEFAULT_POLL_INTERVAL_MILLISECONDS = 2_000;
  public static final int DEFAULT_RETRY_INTERVAL_MILLISECONDS = 30_000;
  public static final int DEFAULT_TIMEOUT_SECONDS = 900;
  public static final String DEFAULT_VPC_CIDR = "10.0.0.0/16";
  public static final Pattern EMAIL_IDENTITY_ARN = Pattern.compile("arn:[a-z-]+:ses:[a-z0-9-]+:[0-9]{12}:identity/[A-Za-z0-9.-]+");
  public static final List<String> REQUIRED = List.of(
      "fusionauth.apiKey",
      "fusionauth.issuer",
      "provisioning.aws.region",
      "provisioning.cloudfront.connectionGroupId",
      "provisioning.cloudfront.distributionId",
      "provisioning.database.url",
      "provisioning.fusionauth.image",
      "provisioning.kubernetes.cluster",
      "provisioning.kubernetes.url",
      "provisioning.route53.zoneId"
  );

  /**
   * Reads the settings. When provisioning is off, nothing else is read or checked.
   *
   * @param config The configuration.
   * @return The settings.
   * @throws IllegalStateException If provisioning is on and a required setting is missing.
   */
  public static ProvisioningSettings from(Configuration config) {
    if (!config.getBoolean("provisioning.enabled", false)) {
      return new ProvisioningSettings(null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, null, false, null, null, null, null, null, null, null, null, null, null, null, null);
    }

    List<String> missing = new ArrayList<>();
    for (String name : REQUIRED) {
      if (value(config, name) == null) {
        missing.add(name);
      }
    }

    // The admin login comes from a secret, or from a username and a password
    String secretARN = value(config, "provisioning.database.secretARN");
    String username = value(config, "provisioning.database.username");
    String password = value(config, "provisioning.database.password");
    if (secretARN == null && (username == null || password == null)) {
      missing.add("provisioning.database.secretARN, or both provisioning.database.username and provisioning.database.password");
    }

    // The key that encrypts the instances' API keys comes from a secret too, or from a setting
    String apiKeySecretARN = value(config, "provisioning.apiKey.secretARN");
    String apiKeyEncryptionKey = value(config, "provisioning.apiKey.encryptionKey");
    if (apiKeySecretARN == null && apiKeyEncryptionKey == null) {
      missing.add("provisioning.apiKey.secretARN, or provisioning.apiKey.encryptionKey");
    }

    String emailIdentityARN = value(config, "provisioning.email.identityARN");
    if (emailIdentityARN != null && !EMAIL_IDENTITY_ARN.matcher(emailIdentityARN).matches()) {
      throw new IllegalStateException("The configuration setting [provisioning.email.identityARN] is [" + emailIdentityARN + "] and must be the ARN of an SES identity");
    }

    if (!missing.isEmpty()) {
      throw new IllegalStateException("Missing required configuration settings [" + String.join(", ", missing) + "]");
    }

    int claim = positive(config, "provisioning.claimSeconds", DEFAULT_CLAIM_SECONDS);
    int pollInterval = positive(config, "provisioning.pollIntervalMilliseconds", DEFAULT_POLL_INTERVAL_MILLISECONDS);
    int retryInterval = positive(config, "provisioning.retryIntervalMilliseconds", DEFAULT_RETRY_INTERVAL_MILLISECONDS);
    int timeout = positive(config, "provisioning.timeoutSeconds", DEFAULT_TIMEOUT_SECONDS);
    String endpoint = value(config, "provisioning.aws.endpoint");
    String issuer = value(config, "fusionauth.issuer");
    return new ProvisioningSettings(
        value(config, "fusionauth.apiKey"),
        issuer.endsWith("/") ? issuer.substring(0, issuer.length() - 1) : issuer,
        apiKeyEncryptionKey,
        apiKeySecretARN,
        endpoint != null ? URI.create(endpoint) : null,
        value(config, "provisioning.aws.region"),
        value(config, "provisioning.kubernetes.certificateAuthority"),
        Duration.ofSeconds(claim),
        value(config, "provisioning.kubernetes.cluster"),
        value(config, "provisioning.cloudfront.connectionGroupId"),
        Objects.requireNonNullElse(value(config, "provisioning.database.instanceURL"), value(config, "provisioning.database.url")),
        password,
        secretARN,
        value(config, "provisioning.database.url"),
        username,
        value(config, "provisioning.cloudfront.distributionId"),
        Objects.requireNonNullElse(value(config, "provisioning.email.host"), DEFAULT_EMAIL_HOST),
        emailIdentityARN,
        true,
        value(config, "provisioning.kubernetes.gatewayName"),
        Objects.requireNonNullElse(value(config, "provisioning.kubernetes.gatewayNamespace"), DEFAULT_GATEWAY_NAMESPACE),
        value(config, "provisioning.fusionauth.image"),
        value(config, "provisioning.instance.url"),
        value(config, "provisioning.kubernetes.url"),
        value(config, "provisioning.license.key"),
        value(config, "provisioning.license.secretARN"),
        Duration.ofMillis(pollInterval),
        Duration.ofMillis(retryInterval),
        Duration.ofSeconds(timeout),
        Objects.requireNonNullElse(value(config, "provisioning.kubernetes.vpcCIDR"), DEFAULT_VPC_CIDR),
        value(config, "provisioning.route53.zoneId")
    );
  }

  private static int positive(Configuration config, String name, int defaultValue) {
    int value = config.getInteger(name, defaultValue);
    if (value <= 0) {
      throw new IllegalStateException("The configuration setting [" + name + "] is [" + value + "] and must be greater than zero");
    }

    return value;
  }

  // A blank value is the same as a missing one, so that an empty environment variable does not count as set.
  private static String value(Configuration config, String name) {
    String value = config.get(name);
    return value == null || value.isBlank() ? null : value.trim();
  }

  /**
   * Leaves out the admin password and the keys.
   */
  @Override
  public String toString() {
    return "ProvisioningSettings[enabled=[" + enabled + "], awsRegion=[" + awsRegion + "], cluster=[" + cluster + "], image=[" + image + "]]";
  }
}
