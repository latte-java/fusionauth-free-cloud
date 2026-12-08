/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
module org.lattejava.fafc {
  requires com.zaxxer.hikari;
  requires org.jooq;
  requires org.lattejava.database;
  requires org.lattejava.http;
  requires org.lattejava.jwt;
  requires org.lattejava.web;
  requires org.postgresql.jdbc;

  exports org.lattejava.fafc;
  exports org.lattejava.fafc.controller;
  exports org.lattejava.fafc.db;
  exports org.lattejava.fafc.error;
  exports org.lattejava.fafc.model;
  exports org.lattejava.fafc.security;
  exports org.lattejava.fafc.service;
  exports org.lattejava.fafc.service.validation;

  // jOOQ reflectively instantiates the generated table-record classes.
  opens org.lattejava.fafc.db.jooq.tables.records to org.jooq;
}
