/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.service;

import module java.base;
import module org.lattejava.fafc;
import module org.testng;
import module software.amazon.awssdk.auth;

import static org.testng.Assert.*;

@Test
public class EKSTokenTest {
  @Test
  public void create() {
    // Use case: A token is a short-lived signed URL that asks STS, in the cluster's region, who the caller is. The
    // cluster name is one of the signed headers, so the token works for that cluster only.
    AwsCredentialsProvider credentials = StaticCredentialsProvider.create(AwsBasicCredentials.create("AKIAIOSFODNN7EXAMPLE", "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"));
    String token = new EKSToken(credentials, "us-east-2", "fafc").create();

    // The token is the URL, Base64 URL encoded without padding.
    assertTrue(token.startsWith("k8s-aws-v1."), token);
    String encoded = token.substring("k8s-aws-v1.".length());
    assertFalse(encoded.contains("="), encoded);
    URI url = URI.create(new String(Base64.getUrlDecoder().decode(encoded), StandardCharsets.UTF_8));
    assertEquals(url.getScheme(), "https");
    assertEquals(url.getHost(), "sts.us-east-2.amazonaws.com");
    assertEquals(url.getPath(), "/");

    // The query holds the request and its signature.
    Map<String, String> query = new HashMap<>();
    for (String pair : url.getRawQuery().split("&")) {
      String[] parts = pair.split("=", 2);
      query.put(parts[0], URLDecoder.decode(parts[1], StandardCharsets.UTF_8));
    }

    assertEquals(query.get("Action"), "GetCallerIdentity");
    assertEquals(query.get("Version"), "2011-06-15");
    assertEquals(query.get("X-Amz-Algorithm"), "AWS4-HMAC-SHA256");
    assertEquals(query.get("X-Amz-Expires"), "60");
    assertEquals(query.get("X-Amz-SignedHeaders"), "host;x-k8s-aws-id");
    assertTrue(query.get("X-Amz-Credential").matches("AKIAIOSFODNN7EXAMPLE/\\d{8}/us-east-2/sts/aws4_request"), query.get("X-Amz-Credential"));
    assertTrue(query.get("X-Amz-Signature").matches("[0-9a-f]{64}"), query.get("X-Amz-Signature"));
  }

  @Test
  public void create_perCluster() {
    // Use case: Tokens for two clusters have different signatures, because the cluster name is signed.
    AwsCredentialsProvider credentials = StaticCredentialsProvider.create(AwsBasicCredentials.create("AKIAIOSFODNN7EXAMPLE", "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"));
    String first = signature(new EKSToken(credentials, "us-east-2", "fafc").create());
    String second = signature(new EKSToken(credentials, "us-east-2", "other").create());
    assertNotEquals(first, second);
  }

  private String signature(String token) {
    String url = new String(Base64.getUrlDecoder().decode(token.substring("k8s-aws-v1.".length())), StandardCharsets.UTF_8);
    return url.substring(url.indexOf("X-Amz-Signature="));
  }
}
