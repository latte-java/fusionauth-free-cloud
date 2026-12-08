/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
module org.lattejava.fafc.tests {
  requires org.lattejava.fafc;
  requires org.lattejava.http;
  requires org.lattejava.web;
  requires org.testng;

  opens org.lattejava.fafc.tests to org.testng;
}
