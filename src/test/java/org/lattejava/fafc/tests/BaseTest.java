/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests;

import module org.lattejava.web;
import module org.testng;

import org.lattejava.fafc.Main;

public abstract class BaseTest {
  public static Main main;
  public static OIDCTestFixture oidc;
  public static WebTest test = new WebTest(8081);

  @AfterSuite
  public static void afterSuite() {
    main.close();
  }

  @BeforeSuite
  public static void beforeSuite() {
    main = new Main(8081);
    main.main();
    oidc = new OIDCTestFixture(test, main.oidcConfig);
  }

  @AfterMethod
  public void afterMethod() {
    oidc.logout();
  }
}
