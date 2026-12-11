/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.controller;

import module java.base;
import module org.lattejava.fafc;
import module org.lattejava.http;
import module org.lattejava.web;

/**
 * The public pages that tell a visitor about FusionAuth Free Cloud. None of them need a login.
 */
public class BrochureController {
  private final JTETemplates templates;

  public BrochureController(JTETemplates templates) {
    this.templates = templates;
  }

  public void buildTime(HTTPRequest req, HTTPResponse res) throws IOException {
    templates.html("pages/build-time.jte", req, res, Map.of("view", Services.timesheetService().buildTime()));
  }

  public void costs(HTTPRequest req, HTTPResponse res) throws IOException {
    templates.html("pages/costs.jte", req, res, Map.of());
  }

  public void index(HTTPRequest req, HTTPResponse res) throws IOException {
    templates.html("pages/brochure.jte", req, res, Map.of());
  }

  /**
   * Tells every crawler to stay away from the whole site.
   */
  public void robots(HTTPRequest req, HTTPResponse res) throws IOException {
    res.setStatus(200);
    res.setHeader("Content-Type", "text/plain");
    res.getWriter().write("User-agent: *\nDisallow: /\n");
  }
}
