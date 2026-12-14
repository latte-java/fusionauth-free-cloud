/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
module org.lattejava.fafc.tests {
  requires java.net.http;
  requires java.sql;
  requires java.xml;
  requires org.lattejava.fafc;
  requires org.lattejava.http;
  requires org.lattejava.web;
  requires org.postgresql.jdbc;
  requires org.testng;

  opens org.lattejava.fafc.tests to org.testng;
  opens org.lattejava.fafc.tests.controller to org.testng;
  opens org.lattejava.fafc.tests.db to org.testng;
  opens org.lattejava.fafc.tests.model to org.testng;
  opens org.lattejava.fafc.tests.relay to org.testng;
  opens org.lattejava.fafc.tests.service to org.testng;
}
