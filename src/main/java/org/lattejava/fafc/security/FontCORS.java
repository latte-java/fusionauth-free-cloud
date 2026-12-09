/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.security;

import module java.base;
import module org.lattejava.http;
import module org.lattejava.web;

/**
 * Lets pages on other sites load the app's font files. A browser only uses a font from another site if the response
 * says the site may, and the FusionAuth theme loads the app's fonts so that its pages match the app's own pages.
 * <p>
 * Install this before the static files. The fonts are public and the same for every visitor, so any site may load
 * them.
 */
public class FontCORS implements Middleware {
  public static final List<String> PATH_PREFIXES = List.of("/static/fonts/", "/static/webfonts/");

  @Override
  public void handle(HTTPRequest req, HTTPResponse res, MiddlewareChain chain) throws Exception {
    String path = req.getPath();
    if (path != null && PATH_PREFIXES.stream().anyMatch(path::startsWith)) {
      res.setHeader("Access-Control-Allow-Origin", "*");
    }

    chain.next(req, res);
  }
}
