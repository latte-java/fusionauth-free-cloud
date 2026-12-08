/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.service;

import module java.base;
import module org.lattejava.fafc;
import module org.testng;

import static org.testng.Assert.*;

/**
 * The parts of the client that the provisioning tests cannot reach, because the fake cloud does not use TLS.
 */
@Test
public class KubernetesClientTest {
  // A self-signed certificate made for this test, in the form EKS reports a cluster's authority: a Base64 encoded PEM
  // file. It is public, and nothing trusts it.
  private static final String CERTIFICATE_AUTHORITY =
      "LS0tLS1CRUdJTiBDRVJUSUZJQ0FURS0tLS0tCk1JSURDekNDQWZPZ0F3SUJBZ0lVZTR5Y2FJdHFZQjhiY01GUWJOY1llc3JGQWd3" +
      "d0RRWUpLb1pJaHZjTkFRRUwKQlFBd0ZURVRNQkVHQTFVRUF3d0thM1ZpWlhKdVpYUmxjekFlRncweU5qRXlNRGd4T1RBd01EUmFG" +
      "dzB6TmpFeQpNRFV4T1RBd01EUmFNQlV4RXpBUkJnTlZCQU1NQ210MVltVnlibVYwWlhNd2dnRWlNQTBHQ1NxR1NJYjNEUUVCCkFR" +
      "VUFBNElCRHdBd2dnRUtBb0lCQVFDWmxEUFRWVjBrbDlHMzhDL25xMzBBUFhJdzlGT0I3VE5vcGxCWFFtRE8KMWNXK1V3VXlwZ2U2" +
      "ZkJKVDJ1bW1lY3ZranIyUzg0cVdURCtWZHZOT0MxUVRWdEhSWHVxSlRZRnprNmoyM2VYYwo0OXI0L1F1YWUwY2dDWkZYdjFuVkU5" +
      "VVVoN3FUSzJjV2oxaEZjY3o1Z2tUQ0k5dzZwTVBGWkhsYTc3Z0kvcmtKClowZFNjQjJTZmg1SUNsRzdEQk5PMmlEWWx6RnE0M2Jr" +
      "SjFwSmpkK3F5SUZaTmNjaGpraHY1MWFHQnRnakVVVG4KSmwvd1JML0x4aTdLL1ozaEEvS1R4REQ3NGtySnBLRHdPZXlTTW1lRkQw" +
      "QWFZd1k3emV2cWk2TXVIRVN2ZTc4eQo2Yk91bUc1NzAzL0ZBU25pSjcxOVltMHZWVmxMY09QTEFVWEowK29Gc2FGdEFnTUJBQUdq" +
      "VXpCUk1CMEdBMVVkCkRnUVdCQlNLenhwQUFuWkowaDFNSEU3V3MrMWE5WHJWM3pBZkJnTlZIU01FR0RBV2dCU0t6eHBBQW5aSjBo" +
      "MU0KSEU3V3MrMWE5WHJWM3pBUEJnTlZIUk1CQWY4RUJUQURBUUgvTUEwR0NTcUdTSWIzRFFFQkN3VUFBNElCQVFBZwpJTXUrNCtv" +
      "TmJqdmtka052ZEdKZnhZc3dVSE9uUVJqWnRFWGhZOGFhRzQ1a01NWUdrcWZUaHdQMzYwTjg3Q0pqClFNQjJSZ0lJbXVLUjh6dUpk" +
      "UlovbUhlMTFJdThnOFIyRjhwMlh0ZFF5MzNoVjlIMHp5UkxjaldmNURMMzlQbGEKWEY0TXZPWFlDWTVxTVpqdDlyZUhQOWVEMTNG" +
      "Mm9JSXBJOWdQK2pLOWYrVE9wZ1ZGaGNYSFB5NW1LTCtsOE00QQpzanVRd2dKa0drbXJGRHB5MExCMFlyRVFZUG84Q1F1Z2w1bnVV" +
      "MXlDVndBRktjd1FWb0c2OEt5cFhhTFJvZFptClRnSFp1K1BiSEc2bEZxbGJKUnQweWpZZmlZendBSklZYTZ3KzByR0xBK1dxZDly" +
      "L1JpZ1ZZaUtyZnlYQjZqalgKa21JYkllN2JJbDB1RnBkeUk3RnUKLS0tLS1FTkQgQ0VSVElGSUNBVEUtLS0tLQo=";

  @Test
  public void certificateAuthority() {
    // Use case: The certificate authority that EKS reports is accepted as it is.
    new KubernetesClient("https://cluster.example.com", CERTIFICATE_AUTHORITY, null);
  }

  @Test(dataProvider = "invalid")
  public void certificateAuthority_invalid(String certificateAuthority, String message) {
    // Use case: A certificate authority that holds no certificate is rejected when the client is built, not on the
    // first request.
    IllegalArgumentException e = expectThrows(IllegalArgumentException.class,
        () -> new KubernetesClient("https://cluster.example.com", certificateAuthority, null));
    assertEquals(e.getMessage(), message);
  }

  @DataProvider
  public Object[][] invalid() {
    String notACertificate = Base64.getEncoder().encodeToString("-----BEGIN CERTIFICATE-----\nnot a certificate\n-----END CERTIFICATE-----\n".getBytes(StandardCharsets.UTF_8));
    return new Object[][]{
        {"not base64 !", "The cluster certificate authority is not a Base64 encoded PEM file"},
        {notACertificate, "The cluster certificate authority is not a Base64 encoded PEM file"},
        {Base64.getEncoder().encodeToString(new byte[0]), "The cluster certificate authority holds no certificates"}
    };
  }
}
