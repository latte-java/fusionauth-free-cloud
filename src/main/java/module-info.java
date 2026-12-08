/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
module org.lattejava.fafc {
  requires org.lattejava.http;
  requires org.lattejava.jwt;
  requires org.lattejava.web;

  exports org.lattejava.fafc;
  exports org.lattejava.fafc.controller;
  exports org.lattejava.fafc.model;
  exports org.lattejava.fafc.service;
}
