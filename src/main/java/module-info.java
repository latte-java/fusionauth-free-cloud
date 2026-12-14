/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
module org.lattejava.fafc {
  requires com.zaxxer.hikari;
  requires java.net.http;
  requires java.sql;
  requires org.jooq;
  requires org.lattejava.database;
  requires org.lattejava.http;
  requires org.lattejava.jwt;
  requires org.lattejava.web;
  requires org.postgresql.jdbc;
  requires software.amazon.awssdk.auth;
  requires software.amazon.awssdk.awscore;
  requires software.amazon.awssdk.core;
  requires software.amazon.awssdk.http;
  requires software.amazon.awssdk.http.auth.aws;
  requires software.amazon.awssdk.http.auth.spi;
  requires software.amazon.awssdk.http.urlconnection;
  requires software.amazon.awssdk.identity.spi;
  requires software.amazon.awssdk.regions;
  requires software.amazon.awssdk.services.cloudfront;
  requires software.amazon.awssdk.services.route53;
  requires software.amazon.awssdk.services.secretsmanager;
  requires software.amazon.awssdk.services.sesv2;

  // Only the annotation processor is needed, at compile time. It generates the JSON readers.
  requires static org.lattejava.json;

  exports org.lattejava.fafc;
  exports org.lattejava.fafc.controller;
  exports org.lattejava.fafc.db;
  exports org.lattejava.fafc.error;
  exports org.lattejava.fafc.model;
  exports org.lattejava.fafc.relay;
  exports org.lattejava.fafc.security;
  exports org.lattejava.fafc.service;
  exports org.lattejava.fafc.service.provisioning;
  exports org.lattejava.fafc.service.validation;

  // jOOQ reflectively instantiates the generated table-record classes.
  opens org.lattejava.fafc.db.jooq.tables.records to org.jooq;
}
