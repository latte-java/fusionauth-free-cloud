/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module java.base;
import module software.amazon.awssdk.http;
import module software.amazon.awssdk.http.auth.aws;
import module software.amazon.awssdk.http.auth.spi;
import module software.amazon.awssdk.identity.spi;

/**
 * Makes the bearer tokens that log in to the Kubernetes API of an EKS cluster. A token is a signed
 * {@code GetCallerIdentity} URL for AWS STS. Nothing is sent to STS here. The cluster calls the URL to learn which IAM
 * identity signed it, then gives that identity the access that its EKS access entry allows.
 */
public class EKSToken {
  public static final String PREFIX = "k8s-aws-v1.";
  // EKS rejects a URL that is valid for longer than 15 minutes. One minute is what the AWS command line tool uses.
  private static final Duration EXPIRATION = Duration.ofSeconds(60);
  private final String cluster;
  private final IdentityProvider<? extends AwsCredentialsIdentity> credentials;
  private final String region;
  private final AwsV4HttpSigner signer = AwsV4HttpSigner.create();

  public EKSToken(IdentityProvider<? extends AwsCredentialsIdentity> credentials, String region, String cluster) {
    this.cluster = cluster;
    this.credentials = credentials;
    this.region = region;
  }

  /**
   * @return A new token. A token is cheap to make and short lived, so make one for every request.
   */
  public String create() {
    // The cluster name is a signed header, so a token for one cluster does not work on another
    SdkHttpRequest request = SdkHttpRequest.builder()
                                           .method(SdkHttpMethod.GET)
                                           .uri(URI.create("https://sts." + region + ".amazonaws.com/"))
                                           .appendRawQueryParameter("Action", "GetCallerIdentity")
                                           .appendRawQueryParameter("Version", "2011-06-15")
                                           .appendHeader("x-k8s-aws-id", cluster)
                                           .build();
    AwsCredentialsIdentity identity = credentials.resolveIdentity().join();
    SignedRequest signed = signer.sign(r -> r.identity(identity)
                                             .request(request)
                                             .putProperty(AwsV4FamilyHttpSigner.SERVICE_SIGNING_NAME, "sts")
                                             .putProperty(AwsV4HttpSigner.REGION_NAME, region)
                                             .putProperty(AwsV4FamilyHttpSigner.AUTH_LOCATION, AwsV4FamilyHttpSigner.AuthLocation.QUERY_STRING)
                                             .putProperty(AwsV4FamilyHttpSigner.EXPIRATION_DURATION, EXPIRATION));
    String url = signed.request().getUri().toString();
    return PREFIX + Base64.getUrlEncoder().withoutPadding().encodeToString(url.getBytes(StandardCharsets.UTF_8));
  }
}
